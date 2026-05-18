package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.healthy.server.dto.AiChatMessageVO;
import com.healthy.server.dto.AiChatRequest;
import com.healthy.server.dto.AiChatResponse;
import com.healthy.server.entity.AiChatMessageEntity;
import com.healthy.server.entity.AiChatSessionEntity;
import com.healthy.server.mapper.AiChatMessageMapper;
import com.healthy.server.mapper.AiChatSessionMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Deque;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import static org.springframework.http.HttpStatus.BAD_REQUEST;
import static org.springframework.http.HttpStatus.NOT_FOUND;
import static org.springframework.http.HttpStatus.TOO_MANY_REQUESTS;

@Service
public class AiChatService {
    private static final Logger log = LoggerFactory.getLogger(AiChatService.class);

    private final AiChatSessionMapper aiChatSessionMapper;
    private final AiChatMessageMapper aiChatMessageMapper;
    private final RagRetrievalService ragRetrievalService;
    private final DeepSeekClient deepSeekClient;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Value("${ai.prompt.max-context-items:20}")
    private int maxContextItems;

    private final Map<Integer, Deque<Long>> userRequestWindow = new ConcurrentHashMap<>();

    public AiChatService(AiChatSessionMapper aiChatSessionMapper,
                         AiChatMessageMapper aiChatMessageMapper,
                         RagRetrievalService ragRetrievalService,
                         DeepSeekClient deepSeekClient) {
        this.aiChatSessionMapper = aiChatSessionMapper;
        this.aiChatMessageMapper = aiChatMessageMapper;
        this.ragRetrievalService = ragRetrievalService;
        this.deepSeekClient = deepSeekClient;
    }

    public AiChatResponse chat(AiChatRequest request) {
        validateRequest(request);
        checkRateLimit(request.getUser_id());

        Integer sessionId = ensureSession(request.getSession_id(), request.getUser_id(), request.getMessage());
        String now = Instant.now().toString();

        AiChatMessageEntity userMessage = new AiChatMessageEntity();
        userMessage.setSession_id(sessionId);
        userMessage.setRole("user");
        userMessage.setContent(request.getMessage());
        userMessage.setCreate_time(now);
        userMessage.setCitations_json("[]");
        aiChatMessageMapper.insert(userMessage);

        boolean dbQuestion = isDatabaseQuestion(request.getMessage());
        RagRetrievalService.RagPack ragPack = dbQuestion
                ? ragRetrievalService.buildContext(request.getUser_id(), request.getMessage(), maxContextItems)
                : new RagRetrievalService.RagPack("", Collections.emptyList());

        String answer;
        try {
            answer = dbQuestion
                    ? deepSeekClient.chatWithRag(request.getMessage(), ragPack.context())
                    : deepSeekClient.chatGeneral(request.getMessage());
        } catch (Exception ex) {
            log.error("AI chat failed: userId={}, sessionId={}", request.getUser_id(), sessionId, ex);
            answer = "AI 服务暂时不可用，请稍后重试。";
        }

        AiChatMessageEntity assistantMessage = new AiChatMessageEntity();
        assistantMessage.setSession_id(sessionId);
        assistantMessage.setRole("assistant");
        assistantMessage.setContent(answer);
        assistantMessage.setCreate_time(Instant.now().toString());
        assistantMessage.setCitations_json(toJson(ragPack.citations()));
        aiChatMessageMapper.insert(assistantMessage);

        AiChatSessionEntity session = aiChatSessionMapper.selectById(sessionId);
        if (session != null) {
            session.setUpdate_time(Instant.now().toString());
            aiChatSessionMapper.updateById(session);
        }

        return new AiChatResponse(sessionId, answer, ragPack.citations());
    }

    private boolean isDatabaseQuestion(String message) {
        String q = message == null ? "" : message.toLowerCase();
        String[] keywords = {
                "我", "我的", "最近", "心率", "血压", "呼吸", "睡眠",
                "运动", "卡路里", "健康数据", "体征", "采样", "记录",
                "vital", "sport", "healthy", "user", "database", "db"
        };
        for (String keyword : keywords) {
            if (q.contains(keyword)) {
                return true;
            }
        }
        return false;
    }

    public List<AiChatMessageVO> getSessionMessages(Integer sessionId) {
        AiChatSessionEntity session = aiChatSessionMapper.selectById(sessionId);
        if (session == null) {
            throw new ResponseStatusException(NOT_FOUND, "session not found");
        }
        List<AiChatMessageEntity> messages = aiChatMessageMapper.selectList(
                new LambdaQueryWrapper<AiChatMessageEntity>()
                        .eq(AiChatMessageEntity::getSession_id, sessionId)
                        .orderByAsc(AiChatMessageEntity::getId)
        );

        List<AiChatMessageVO> result = new ArrayList<>();
        for (AiChatMessageEntity message : messages) {
            result.add(new AiChatMessageVO(
                    message.getId(),
                    message.getSession_id(),
                    message.getRole(),
                    message.getContent(),
                    parseCitations(message.getCitations_json()),
                    message.getCreate_time()
            ));
        }
        return result;
    }

    private void validateRequest(AiChatRequest request) {
        if (request.getUser_id() == null) {
            throw new ResponseStatusException(BAD_REQUEST, "user_id is required");
        }
        if (request.getMessage() == null || request.getMessage().isBlank()) {
            throw new ResponseStatusException(BAD_REQUEST, "message is required");
        }
        if (request.getMessage().length() > 1000) {
            throw new ResponseStatusException(BAD_REQUEST, "message too long");
        }
    }

    private void checkRateLimit(Integer userId) {
        long now = System.currentTimeMillis();
        long windowMs = 60_000;
        int maxRequests = 30;

        Deque<Long> queue = userRequestWindow.computeIfAbsent(userId, ignored -> new ArrayDeque<>());
        synchronized (queue) {
            while (!queue.isEmpty() && now - queue.peekFirst() > windowMs) {
                queue.pollFirst();
            }
            if (queue.size() >= maxRequests) {
                throw new ResponseStatusException(TOO_MANY_REQUESTS, "too many requests");
            }
            queue.offerLast(now);
        }
    }

    private Integer ensureSession(Integer sessionId, Integer userId, String firstQuestion) {
        if (sessionId == null) {
            AiChatSessionEntity session = new AiChatSessionEntity();
            session.setUser_id(userId);
            session.setTitle(buildSessionTitle(firstQuestion));
            session.setCreate_time(Instant.now().toString());
            session.setUpdate_time(Instant.now().toString());
            aiChatSessionMapper.insert(session);
            return session.getId();
        }

        AiChatSessionEntity existing = aiChatSessionMapper.selectById(sessionId);
        if (existing == null) {
            throw new ResponseStatusException(NOT_FOUND, "session not found");
        }
        if (!userId.equals(existing.getUser_id())) {
            throw new ResponseStatusException(BAD_REQUEST, "session does not belong to current user");
        }
        return sessionId;
    }

    private String buildSessionTitle(String question) {
        String clean = question.trim().replaceAll("\\s+", " ");
        return clean.length() <= 20 ? clean : clean.substring(0, 20);
    }

    private String toJson(List<Map<String, Object>> citations) {
        try {
            return objectMapper.writeValueAsString(citations);
        } catch (Exception ex) {
            return "[]";
        }
    }

    private List<Map<String, Object>> parseCitations(String json) {
        if (json == null || json.isBlank()) {
            return Collections.emptyList();
        }
        try {
            return objectMapper.readValue(json, new TypeReference<List<Map<String, Object>>>() {
            });
        } catch (Exception ex) {
            return Collections.emptyList();
        }
    }
}

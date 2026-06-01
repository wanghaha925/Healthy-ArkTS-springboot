package com.healthy.server.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.List;
import java.util.Map;

@Service
public class DeepSeekClient {
    private final RestTemplate restTemplate = new RestTemplate();

    @Value("${ai.provider:deepseek}")
    private String provider;

    @Value("${ai.deepseek.base-url:https://api.deepseek.com}")
    private String deepseekBaseUrl;

    @Value("${ai.deepseek.api-key:}")
    private String deepseekApiKey;

    @Value("${ai.deepseek.model:deepseek-chat}")
    private String deepseekModel;

    @Value("${ai.glm.base-url:https://open.bigmodel.cn/api/paas/v4}")
    private String glmBaseUrl;

    @Value("${ai.glm.api-key:}")
    private String glmApiKey;

    @Value("${ai.glm.model:glm-4-flash}")
    private String glmModel;

    @Value("${ai.nvidia.base-url:https://integrate.api.nvidia.com/v1}")
    private String nvidiaBaseUrl;

    @Value("${ai.nvidia.api-key:}")
    private String nvidiaApiKey;

    @Value("${ai.nvidia.model:stepfun-ai/step-3.5-flash}")
    private String nvidiaModel;

    public String chatWithRag(String userQuestion, String ragContext) {
        String systemPrompt = "你是健康应用助手。优先基于检索上下文回答。"
                + "如果上下文不足，请明确说明不确定，再补充一般性建议。"
                + "不要编造用户数据。";
        String userPrompt = "【检索上下文】\n" + ragContext + "\n\n【用户问题】\n" + userQuestion;
        return chatInternal(systemPrompt, userPrompt, 0.2);
    }

    public String chatGeneral(String userQuestion) {
        String systemPrompt = "你是健康应用助手。可以基于通用医学健康常识回答。"
                + "若涉及诊断或用药，提醒用户以医生意见为准。";
        return chatInternal(systemPrompt, userQuestion, 0.4);
    }

    private String chatInternal(String systemPrompt, String userPrompt, double temperature) {
        String baseUrl = resolveBaseUrl();
        String apiKey = resolveApiKey();
        String model = resolveModel();
        if (apiKey == null || apiKey.isBlank()) {
            throw new IllegalStateException("AI API key is not configured");
        }

        Map<String, Object> payload = Map.of(
                "model", model,
                "messages", List.of(
                        Map.of("role", "system", "content", systemPrompt),
                        Map.of("role", "user", "content", userPrompt)
                ),
                "temperature", temperature
        );

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.setBearerAuth(apiKey);
        HttpEntity<Map<String, Object>> request = new HttpEntity<>(payload, headers);

        ResponseEntity<Map> response = restTemplate.postForEntity(baseUrl + "/chat/completions", request, Map.class);
        Map<?, ?> body = response.getBody();
        if (body == null || body.get("choices") == null) {
            throw new IllegalStateException("AI response is empty");
        }
        List<?> choices = (List<?>) body.get("choices");
        if (choices.isEmpty()) {
            throw new IllegalStateException("AI choices is empty");
        }
        Map<?, ?> firstChoice = (Map<?, ?>) choices.get(0);
        Map<?, ?> message = (Map<?, ?>) firstChoice.get("message");
        if (message == null || message.get("content") == null) {
            throw new IllegalStateException("AI message content is empty");
        }
        return String.valueOf(message.get("content"));
    }

    private String resolveBaseUrl() {
        if ("glm".equalsIgnoreCase(provider)) {
            return glmBaseUrl;
        }
        if ("nvidia".equalsIgnoreCase(provider)) {
            return nvidiaBaseUrl;
        }
        return deepseekBaseUrl;
    }

    private String resolveApiKey() {
        if ("glm".equalsIgnoreCase(provider)) {
            return glmApiKey;
        }
        if ("nvidia".equalsIgnoreCase(provider)) {
            return nvidiaApiKey;
        }
        return deepseekApiKey;
    }

    private String resolveModel() {
        if ("glm".equalsIgnoreCase(provider)) {
            return glmModel;
        }
        if ("nvidia".equalsIgnoreCase(provider)) {
            return nvidiaModel;
        }
        return deepseekModel;
    }
}


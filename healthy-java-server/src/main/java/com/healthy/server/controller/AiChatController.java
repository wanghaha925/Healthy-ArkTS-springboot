package com.healthy.server.controller;

import com.healthy.server.dto.AiChatMessageVO;
import com.healthy.server.dto.AiChatRequest;
import com.healthy.server.dto.AiChatResponse;
import com.healthy.server.service.AiChatService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/ai/chat")
public class AiChatController {
    private final AiChatService aiChatService;

    public AiChatController(AiChatService aiChatService) {
        this.aiChatService = aiChatService;
    }

    @PostMapping
    public AiChatResponse chat(@RequestBody AiChatRequest request) {
        return aiChatService.chat(request);
    }

    @GetMapping("/session/{sessionId}")
    public List<AiChatMessageVO> sessionHistory(@PathVariable Integer sessionId) {
        return aiChatService.getSessionMessages(sessionId);
    }
}


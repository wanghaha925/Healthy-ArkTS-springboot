package com.healthy.server.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.util.List;
import java.util.Map;

@Data
@AllArgsConstructor
public class AiChatResponse {
    private Integer session_id;
    private String answer;
    private List<Map<String, Object>> citations;
}


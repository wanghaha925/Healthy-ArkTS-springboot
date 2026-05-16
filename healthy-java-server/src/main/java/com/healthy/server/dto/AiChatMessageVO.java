package com.healthy.server.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.util.List;
import java.util.Map;

@Data
@AllArgsConstructor
public class AiChatMessageVO {
    private Integer id;
    private Integer session_id;
    private String role;
    private String content;
    private List<Map<String, Object>> citations;
    private String create_time;
}


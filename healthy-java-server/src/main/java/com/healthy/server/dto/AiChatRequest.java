package com.healthy.server.dto;

import lombok.Data;

@Data
public class AiChatRequest {
    private Integer session_id;
    private Integer user_id;
    private String message;
}


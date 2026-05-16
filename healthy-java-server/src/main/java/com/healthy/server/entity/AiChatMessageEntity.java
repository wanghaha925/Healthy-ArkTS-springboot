package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("ai_chat_message")
public class AiChatMessageEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer session_id;
    private String role;
    private String content;
    private String citations_json;
    private String create_time;
}


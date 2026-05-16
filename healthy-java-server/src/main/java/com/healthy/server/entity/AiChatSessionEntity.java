package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("ai_chat_session")
public class AiChatSessionEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer user_id;
    private String title;
    private String create_time;
    private String update_time;
}


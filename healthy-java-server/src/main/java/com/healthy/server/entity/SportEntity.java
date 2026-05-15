package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("sport")
public class SportEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer user_id;
    private String calorie;
    private String average_heartbeat;
    private String create_time;
}


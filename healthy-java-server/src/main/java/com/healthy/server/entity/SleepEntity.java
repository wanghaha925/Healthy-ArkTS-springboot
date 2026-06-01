package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("sleep")
public class SleepEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer user_id;
    private Integer duration_minutes;
    private String record_time;
}

package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("healthy")
public class HealthyEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer user_id;
    private String heart_rate;
    private String max_rate;
    private String state_rate;
    private String lactic_acid_valve_heart_rate;
    private String sleep_time;
    private String blood_pressure;
    private String create_time;
}


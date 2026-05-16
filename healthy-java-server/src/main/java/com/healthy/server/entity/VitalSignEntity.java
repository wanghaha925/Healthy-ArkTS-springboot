package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("vital_sign")
public class VitalSignEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer user_id;
    private Integer systolic;
    private Integer diastolic;
    private Integer respiratory_rate;
    private Integer heart_rate;
    private String sample_time;
}


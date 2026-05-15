package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("healthy_news")
public class HealthyNewsEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String title;
    private String content;
    private String image_source;
    private String reporter;
    private String create_time;
}


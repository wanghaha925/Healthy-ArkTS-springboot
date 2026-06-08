package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("diet_advice")
public class DietAdviceEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String title;
    private String content;
    private String tag;
    private String color;
    private String emoji;
}

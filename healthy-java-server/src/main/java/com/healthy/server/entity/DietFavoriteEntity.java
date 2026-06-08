package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("diet_favorite")
public class DietFavoriteEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer user_id;
    private Integer advice_id;
    private String create_time;
}

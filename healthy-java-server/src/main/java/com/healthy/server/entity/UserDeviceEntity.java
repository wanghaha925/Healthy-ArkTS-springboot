package com.healthy.server.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("user_device")
public class UserDeviceEntity {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer user_id;
    private String device_name;
    private String device_brand;
    private String device_price;
    private String device_image;
    private String purchase_time;
    private String order_no;
    private Integer pay_status;
    private String pay_method;
    private String pay_token;
}

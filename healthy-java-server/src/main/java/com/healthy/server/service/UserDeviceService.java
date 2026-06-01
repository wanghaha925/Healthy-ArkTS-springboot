package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.healthy.server.entity.UserDeviceEntity;
import com.healthy.server.mapper.UserDeviceMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

@Service
public class UserDeviceService {
    private final UserDeviceMapper userDeviceMapper;

    public UserDeviceService(UserDeviceMapper userDeviceMapper) {
        this.userDeviceMapper = userDeviceMapper;
    }

    public List<UserDeviceEntity> findByUserId(Integer userId) {
        if (userId == null) {
            return Collections.emptyList();
        }
        return userDeviceMapper.selectList(
                new LambdaQueryWrapper<UserDeviceEntity>()
                        .eq(UserDeviceEntity::getUser_id, userId)
                        .orderByDesc(UserDeviceEntity::getId)
        );
    }

    public UserDeviceEntity findById(Integer id) {
        if (id == null) {
            return null;
        }
        return userDeviceMapper.selectById(id);
    }

    public UserDeviceEntity create(UserDeviceEntity device) {
        if (device.getPurchase_time() == null || device.getPurchase_time().isBlank()) {
            device.setPurchase_time(Instant.now().toString());
        }
        if (device.getOrder_no() == null || device.getOrder_no().isBlank()) {
            device.setOrder_no("ORD" + System.currentTimeMillis());
        }
        if (device.getPay_status() == null) {
            device.setPay_status(0);
        }
        if (device.getPay_token() == null || device.getPay_token().isBlank()) {
            device.setPay_token(UUID.randomUUID().toString().replace("-", ""));
        }
        userDeviceMapper.insert(device);
        return userDeviceMapper.selectById(device.getId());
    }

    public UserDeviceEntity confirmPay(Integer id, String payMethod) {
        UserDeviceEntity device = userDeviceMapper.selectById(id);
        if (device == null) {
            return null;
        }
        device.setPay_status(1);
        device.setPay_method(payMethod == null || payMethod.isBlank() ? "wechat" : payMethod);
        device.setPurchase_time(Instant.now().toString());
        userDeviceMapper.updateById(device);
        return device;
    }

    public enum PayResult { SUCCESS, ALREADY_PAID, NOT_FOUND, INVALID_TOKEN }

    public PayResult confirmPayWithToken(Integer id, String token, String payMethod) {
        UserDeviceEntity device = userDeviceMapper.selectById(id);
        if (device == null) {
            return PayResult.NOT_FOUND;
        }
        if (device.getPay_status() != null && device.getPay_status() == 1) {
            return PayResult.ALREADY_PAID;
        }
        if (token == null || device.getPay_token() == null || !token.equals(device.getPay_token())) {
            return PayResult.INVALID_TOKEN;
        }
        device.setPay_status(1);
        device.setPay_method(payMethod == null || payMethod.isBlank() ? "wechat" : payMethod);
        device.setPurchase_time(Instant.now().toString());
        userDeviceMapper.updateById(device);
        return PayResult.SUCCESS;
    }

    public void delete(Integer id) {
        userDeviceMapper.deleteById(id);
    }
}

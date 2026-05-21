package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.healthy.server.entity.VitalSignEntity;
import com.healthy.server.mapper.VitalSignMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Collections;
import java.util.List;

@Service
public class VitalSignService {
    private final VitalSignMapper vitalSignMapper;

    public VitalSignService(VitalSignMapper vitalSignMapper) {
        this.vitalSignMapper = vitalSignMapper;
    }

    public List<VitalSignEntity> findRecentByUserId(Integer userId, Integer limit) {
        if (userId == null) {
            return Collections.emptyList();
        }
        int safeLimit = limit == null ? 10 : Math.max(1, Math.min(limit, 1000));
        return vitalSignMapper.selectList(
                new LambdaQueryWrapper<VitalSignEntity>()
                        .eq(VitalSignEntity::getUser_id, userId)
                        .orderByDesc(VitalSignEntity::getId)
                        .last("LIMIT " + safeLimit)
        );
    }

    public VitalSignEntity create(VitalSignEntity vitalSign) {
        if (vitalSign.getSample_time() == null || vitalSign.getSample_time().isBlank()) {
            vitalSign.setSample_time(Instant.now().toString());
        }
        vitalSignMapper.insert(vitalSign);
        return vitalSignMapper.selectById(vitalSign.getId());
    }

    public void delete(Integer id) {
        vitalSignMapper.deleteById(id);
    }
}


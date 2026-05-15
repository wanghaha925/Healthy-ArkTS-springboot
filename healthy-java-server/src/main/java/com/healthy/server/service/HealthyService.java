package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.healthy.server.entity.HealthyEntity;
import com.healthy.server.mapper.HealthyMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;

@Service
public class HealthyService {
    private final HealthyMapper healthyMapper;

    public HealthyService(HealthyMapper healthyMapper) {
        this.healthyMapper = healthyMapper;
    }

    public List<HealthyEntity> findAll() {
        QueryWrapper<HealthyEntity> query = new QueryWrapper<>();
        query.orderByDesc("id");
        return healthyMapper.selectList(query);
    }

    public HealthyEntity findById(Integer id) {
        return healthyMapper.selectById(id);
    }

    public HealthyEntity findLatestByUserId(Integer userId) {
        return healthyMapper.selectOne(
                new LambdaQueryWrapper<HealthyEntity>()
                        .eq(HealthyEntity::getUser_id, userId)
                        .orderByDesc(HealthyEntity::getId)
                        .last("LIMIT 1")
        );
    }

    public HealthyEntity create(HealthyEntity healthy) {
        if (healthy.getHeart_rate() == null) {
            healthy.setHeart_rate("");
        }
        if (healthy.getMax_rate() == null) {
            healthy.setMax_rate("");
        }
        if (healthy.getState_rate() == null) {
            healthy.setState_rate("");
        }
        if (healthy.getLactic_acid_valve_heart_rate() == null) {
            healthy.setLactic_acid_valve_heart_rate("");
        }
        if (healthy.getSleep_time() == null) {
            healthy.setSleep_time("");
        }
        if (healthy.getBlood_pressure() == null) {
            healthy.setBlood_pressure("");
        }
        if (healthy.getCreate_time() == null || healthy.getCreate_time().isBlank()) {
            healthy.setCreate_time(Instant.now().toString());
        }
        healthyMapper.insert(healthy);
        return healthyMapper.selectById(healthy.getId());
    }

    public void delete(Integer id) {
        healthyMapper.deleteById(id);
    }
}


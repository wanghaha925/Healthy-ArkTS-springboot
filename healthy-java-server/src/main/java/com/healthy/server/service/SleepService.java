package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.healthy.server.entity.SleepEntity;
import com.healthy.server.mapper.SleepMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
public class SleepService {
    private final SleepMapper sleepMapper;

    public SleepService(SleepMapper sleepMapper) {
        this.sleepMapper = sleepMapper;
    }

    public SleepEntity findLatestByUserId(Integer userId) {
        if (userId == null) {
            return null;
        }
        return sleepMapper.selectOne(
                new LambdaQueryWrapper<SleepEntity>()
                        .eq(SleepEntity::getUser_id, userId)
                        .orderByDesc(SleepEntity::getId)
                        .last("LIMIT 1")
        );
    }

    public SleepEntity create(SleepEntity sleep) {
        if (sleep.getRecord_time() == null || sleep.getRecord_time().isBlank()) {
            sleep.setRecord_time(Instant.now().toString());
        }
        sleepMapper.insert(sleep);
        return sleepMapper.selectById(sleep.getId());
    }
}

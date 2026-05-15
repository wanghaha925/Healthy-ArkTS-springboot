package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.healthy.server.entity.SportEntity;
import com.healthy.server.mapper.SportMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;

@Service
public class SportService {
    private final SportMapper sportMapper;

    public SportService(SportMapper sportMapper) {
        this.sportMapper = sportMapper;
    }

    public List<SportEntity> findAll() {
        QueryWrapper<SportEntity> query = new QueryWrapper<>();
        query.orderByDesc("id");
        return sportMapper.selectList(query);
    }

    public SportEntity findById(Integer id) {
        return sportMapper.selectById(id);
    }

    public SportEntity findLatestByUserId(Integer userId) {
        return sportMapper.selectOne(
                new LambdaQueryWrapper<SportEntity>()
                        .eq(SportEntity::getUser_id, userId)
                        .orderByDesc(SportEntity::getId)
                        .last("LIMIT 1")
        );
    }

    public SportEntity create(SportEntity sport) {
        if (sport.getCalorie() == null) {
            sport.setCalorie("");
        }
        if (sport.getAverage_heartbeat() == null) {
            sport.setAverage_heartbeat("");
        }
        if (sport.getCreate_time() == null || sport.getCreate_time().isBlank()) {
            sport.setCreate_time(Instant.now().toString());
        }
        sportMapper.insert(sport);
        return sportMapper.selectById(sport.getId());
    }

    public void delete(Integer id) {
        sportMapper.deleteById(id);
    }
}


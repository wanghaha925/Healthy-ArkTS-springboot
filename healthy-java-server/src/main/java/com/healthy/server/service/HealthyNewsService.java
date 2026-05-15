package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.healthy.server.entity.HealthyNewsEntity;
import com.healthy.server.mapper.HealthyNewsMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;

@Service
public class HealthyNewsService {
    private final HealthyNewsMapper healthyNewsMapper;

    public HealthyNewsService(HealthyNewsMapper healthyNewsMapper) {
        this.healthyNewsMapper = healthyNewsMapper;
    }

    public List<HealthyNewsEntity> findAll() {
        QueryWrapper<HealthyNewsEntity> query = new QueryWrapper<>();
        query.orderByDesc("id");
        return healthyNewsMapper.selectList(query);
    }

    public HealthyNewsEntity create(HealthyNewsEntity healthyNews) {
        if (healthyNews.getTitle() == null) {
            healthyNews.setTitle("");
        }
        if (healthyNews.getContent() == null) {
            healthyNews.setContent("");
        }
        if (healthyNews.getImage_source() == null) {
            healthyNews.setImage_source("");
        }
        if (healthyNews.getReporter() == null) {
            healthyNews.setReporter("");
        }
        if (healthyNews.getCreate_time() == null || healthyNews.getCreate_time().isBlank()) {
            healthyNews.setCreate_time(Instant.now().toString());
        }
        healthyNewsMapper.insert(healthyNews);
        return healthyNewsMapper.selectById(healthyNews.getId());
    }

    public void delete(Integer id) {
        healthyNewsMapper.deleteById(id);
    }
}


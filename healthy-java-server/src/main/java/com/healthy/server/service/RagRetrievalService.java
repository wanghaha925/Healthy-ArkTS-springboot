package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.healthy.server.entity.HealthyEntity;
import com.healthy.server.entity.HealthyNewsEntity;
import com.healthy.server.entity.SportEntity;
import com.healthy.server.entity.UserEntity;
import com.healthy.server.entity.VitalSignEntity;
import com.healthy.server.mapper.HealthyMapper;
import com.healthy.server.mapper.HealthyNewsMapper;
import com.healthy.server.mapper.SportMapper;
import com.healthy.server.mapper.UserMapper;
import com.healthy.server.mapper.VitalSignMapper;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class RagRetrievalService {
    private final UserMapper userMapper;
    private final SportMapper sportMapper;
    private final HealthyMapper healthyMapper;
    private final VitalSignMapper vitalSignMapper;
    private final HealthyNewsMapper healthyNewsMapper;

    public RagRetrievalService(UserMapper userMapper, SportMapper sportMapper, HealthyMapper healthyMapper,
                               VitalSignMapper vitalSignMapper, HealthyNewsMapper healthyNewsMapper) {
        this.userMapper = userMapper;
        this.sportMapper = sportMapper;
        this.healthyMapper = healthyMapper;
        this.vitalSignMapper = vitalSignMapper;
        this.healthyNewsMapper = healthyNewsMapper;
    }

    public RagPack buildContext(Integer userId, String question, int maxContextItems) {
        List<String> chunks = new ArrayList<>();
        List<Map<String, Object>> citations = new ArrayList<>();
        String lowerQ = question == null ? "" : question.toLowerCase(Locale.ROOT);

        UserEntity user = userMapper.selectById(userId);
        if (user != null && (lowerQ.contains("我") || lowerQ.contains("用户") || lowerQ.contains("账号"))) {
            chunks.add(String.format("用户信息: id=%d, username=%s, phone=%s, create_time=%s",
                    user.getId(), user.getUsername(), user.getPhone(), user.getCreate_time()));
            citations.add(Map.of("source", "user", "id", user.getId(), "time", user.getCreate_time()));
        }

        List<SportEntity> sports = sportMapper.selectList(
                new LambdaQueryWrapper<SportEntity>()
                        .eq(SportEntity::getUser_id, userId)
                        .orderByDesc(SportEntity::getId)
                        .last("LIMIT 10")
        );
        for (SportEntity sport : sports) {
            chunks.add(String.format("运动数据: id=%d, calorie=%s, average_heartbeat=%s, create_time=%s",
                    sport.getId(), sport.getCalorie(), sport.getAverage_heartbeat(), sport.getCreate_time()));
            citations.add(Map.of("source", "sport", "id", sport.getId(), "time", sport.getCreate_time()));
        }

        List<HealthyEntity> healthyList = healthyMapper.selectList(
                new LambdaQueryWrapper<HealthyEntity>()
                        .eq(HealthyEntity::getUser_id, userId)
                        .orderByDesc(HealthyEntity::getId)
                        .last("LIMIT 5")
        );
        for (HealthyEntity healthy : healthyList) {
            chunks.add(String.format("健康摘要: id=%d, blood_pressure=%s, heart_rate=%s, sleep_time=%s, create_time=%s",
                    healthy.getId(), healthy.getBlood_pressure(), healthy.getHeart_rate(), healthy.getSleep_time(),
                    healthy.getCreate_time()));
            citations.add(Map.of("source", "healthy", "id", healthy.getId(), "time", healthy.getCreate_time()));
        }

        List<VitalSignEntity> signs = vitalSignMapper.selectList(
                new LambdaQueryWrapper<VitalSignEntity>()
                        .eq(VitalSignEntity::getUser_id, userId)
                        .orderByDesc(VitalSignEntity::getId)
                        .last("LIMIT 30")
        );
        for (VitalSignEntity sign : signs) {
            chunks.add(String.format("生命体征: id=%d, systolic=%d, diastolic=%d, respiratory_rate=%d, heart_rate=%d, sample_time=%s",
                    sign.getId(), safe(sign.getSystolic()), safe(sign.getDiastolic()), safe(sign.getRespiratory_rate()),
                    safe(sign.getHeart_rate()), sign.getSample_time()));
            citations.add(Map.of("source", "vital_sign", "id", sign.getId(), "time", sign.getSample_time()));
        }

        List<HealthyNewsEntity> newsList = healthyNewsMapper.selectList(new QueryWrapper<HealthyNewsEntity>()
                .orderByDesc("id").last("LIMIT 5"));
        for (HealthyNewsEntity news : newsList) {
            chunks.add(String.format("健康资讯: id=%d, title=%s, reporter=%s, create_time=%s",
                    news.getId(), news.getTitle(), news.getReporter(), news.getCreate_time()));
            citations.add(Map.of("source", "healthy_news", "id", news.getId(), "time", news.getCreate_time()));
        }

        int cap = Math.max(1, maxContextItems);
        if (chunks.size() > cap) {
            chunks = chunks.subList(0, cap);
        }
        if (citations.size() > cap) {
            citations = citations.subList(0, cap);
        }

        String context = String.join("\n", chunks);
        return new RagPack(context, citations);
    }

    private int safe(Integer value) {
        return value == null ? 0 : value;
    }

    public record RagPack(String context, List<Map<String, Object>> citations) {
    }
}


package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.healthy.server.entity.DietAdviceEntity;
import com.healthy.server.entity.DietFavoriteEntity;
import com.healthy.server.mapper.DietAdviceMapper;
import com.healthy.server.mapper.DietFavoriteMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class DietFavoriteService {
    private final DietFavoriteMapper dietFavoriteMapper;
    private final DietAdviceMapper dietAdviceMapper;

    public DietFavoriteService(DietFavoriteMapper dietFavoriteMapper, DietAdviceMapper dietAdviceMapper) {
        this.dietFavoriteMapper = dietFavoriteMapper;
        this.dietAdviceMapper = dietAdviceMapper;
    }

    /**
     * 该用户收藏的所有建议：两表关联 —— 先查 diet_favorite 拿 advice_id，再查 diet_advice 取详情。
     * 按收藏时间倒序（最近收藏在前）。
     */
    public List<DietAdviceEntity> findAdviceByUserId(Integer userId) {
        if (userId == null) {
            return Collections.emptyList();
        }
        List<DietFavoriteEntity> favorites = dietFavoriteMapper.selectList(
                new LambdaQueryWrapper<DietFavoriteEntity>()
                        .eq(DietFavoriteEntity::getUser_id, userId)
                        .orderByDesc(DietFavoriteEntity::getId)
        );
        if (favorites.isEmpty()) {
            return Collections.emptyList();
        }
        List<Integer> adviceIds = favorites.stream()
                .map(DietFavoriteEntity::getAdvice_id)
                .collect(Collectors.toList());
        List<DietAdviceEntity> advices = dietAdviceMapper.selectBatchIds(adviceIds);
        // selectBatchIds 不保证顺序，这里按收藏顺序重排
        List<DietAdviceEntity> ordered = new ArrayList<>();
        for (Integer adviceId : adviceIds) {
            advices.stream()
                    .filter(a -> adviceId.equals(a.getId()))
                    .findFirst()
                    .ifPresent(ordered::add);
        }
        return ordered;
    }

    /** 该用户收藏的 advice_id 列表（前端用来标记哪些已收藏）。 */
    public List<Integer> favoriteIds(Integer userId) {
        if (userId == null) {
            return Collections.emptyList();
        }
        return dietFavoriteMapper.selectList(
                        new LambdaQueryWrapper<DietFavoriteEntity>()
                                .eq(DietFavoriteEntity::getUser_id, userId))
                .stream()
                .map(DietFavoriteEntity::getAdvice_id)
                .collect(Collectors.toList());
    }

    /** 新增收藏（已存在则跳过，保证幂等）。 */
    public void add(Integer userId, Integer adviceId) {
        if (userId == null || adviceId == null) {
            return;
        }
        List<DietFavoriteEntity> existing = dietFavoriteMapper.selectList(
                new LambdaQueryWrapper<DietFavoriteEntity>()
                        .eq(DietFavoriteEntity::getUser_id, userId)
                        .eq(DietFavoriteEntity::getAdvice_id, adviceId)
        );
        if (!existing.isEmpty()) {
            return;
        }
        DietFavoriteEntity entity = new DietFavoriteEntity();
        entity.setUser_id(userId);
        entity.setAdvice_id(adviceId);
        entity.setCreate_time(Instant.now().toString());
        dietFavoriteMapper.insert(entity);
    }

    /** 取消收藏。 */
    public void remove(Integer userId, Integer adviceId) {
        if (userId == null || adviceId == null) {
            return;
        }
        dietFavoriteMapper.delete(
                new LambdaQueryWrapper<DietFavoriteEntity>()
                        .eq(DietFavoriteEntity::getUser_id, userId)
                        .eq(DietFavoriteEntity::getAdvice_id, adviceId)
        );
    }
}

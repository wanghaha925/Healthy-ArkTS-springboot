package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.healthy.server.entity.DietAdviceEntity;
import com.healthy.server.mapper.DietAdviceMapper;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public class DietAdviceService {
    private final DietAdviceMapper dietAdviceMapper;

    public DietAdviceService(DietAdviceMapper dietAdviceMapper) {
        this.dietAdviceMapper = dietAdviceMapper;
    }

    public List<DietAdviceEntity> findAll() {
        QueryWrapper<DietAdviceEntity> query = new QueryWrapper<>();
        query.orderByAsc("id");
        return dietAdviceMapper.selectList(query);
    }

    public List<DietAdviceEntity> search(String keyword) {
        if (keyword == null || keyword.isBlank()) {
            return findAll();
        }
        QueryWrapper<DietAdviceEntity> query = new QueryWrapper<>();
        query.and(w -> w.like("title", keyword).or().like("content", keyword));
        query.orderByAsc("id");
        return dietAdviceMapper.selectList(query);
    }

    public List<Map<String, Object>> stats() {
        QueryWrapper<DietAdviceEntity> query = new QueryWrapper<>();
        query.select("tag", "count(*) as cnt").groupBy("tag");
        return dietAdviceMapper.selectMaps(query);
    }

    public DietAdviceEntity create(DietAdviceEntity dietAdvice) {
        if (dietAdvice.getTitle() == null) {
            dietAdvice.setTitle("");
        }
        if (dietAdvice.getContent() == null) {
            dietAdvice.setContent("");
        }
        if (dietAdvice.getTag() == null) {
            dietAdvice.setTag("");
        }
        if (dietAdvice.getColor() == null) {
            dietAdvice.setColor("#607D8B");
        }
        if (dietAdvice.getEmoji() == null) {
            dietAdvice.setEmoji("");
        }
        dietAdviceMapper.insert(dietAdvice);
        return dietAdviceMapper.selectById(dietAdvice.getId());
    }

    public void delete(Integer id) {
        dietAdviceMapper.deleteById(id);
    }
}

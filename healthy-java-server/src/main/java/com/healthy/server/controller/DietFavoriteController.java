package com.healthy.server.controller;

import com.healthy.server.entity.DietAdviceEntity;
import com.healthy.server.service.DietFavoriteService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/diet-favorite")
public class DietFavoriteController {
    private final DietFavoriteService dietFavoriteService;

    public DietFavoriteController(DietFavoriteService dietFavoriteService) {
        this.dietFavoriteService = dietFavoriteService;
    }

    /** 某用户收藏的建议详情列表（两表关联结果）。 */
    @GetMapping("/user/{userId}")
    public List<DietAdviceEntity> findByUser(@PathVariable Integer userId) {
        return dietFavoriteService.findAdviceByUserId(userId);
    }

    /** 某用户收藏的 advice_id 集合。 */
    @GetMapping("/user/{userId}/ids")
    public List<Integer> favoriteIds(@PathVariable Integer userId) {
        return dietFavoriteService.favoriteIds(userId);
    }

    /** 新增收藏，body: {"userId": 1, "adviceId": 2}。 */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public void add(@RequestBody Map<String, Integer> body) {
        dietFavoriteService.add(body.get("userId"), body.get("adviceId"));
    }

    /** 取消收藏。 */
    @DeleteMapping("/user/{userId}/advice/{adviceId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable Integer userId, @PathVariable Integer adviceId) {
        dietFavoriteService.remove(userId, adviceId);
    }
}

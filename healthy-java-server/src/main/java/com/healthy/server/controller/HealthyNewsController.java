package com.healthy.server.controller;

import com.healthy.server.entity.HealthyNewsEntity;
import com.healthy.server.service.HealthyNewsService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/healthy-news")
public class HealthyNewsController {
    private final HealthyNewsService healthyNewsService;

    public HealthyNewsController(HealthyNewsService healthyNewsService) {
        this.healthyNewsService = healthyNewsService;
    }

    @GetMapping
    public List<HealthyNewsEntity> findAll() {
        return healthyNewsService.findAll();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public HealthyNewsEntity create(@RequestBody HealthyNewsEntity healthyNews) {
        return healthyNewsService.create(healthyNews);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Integer id) {
        healthyNewsService.delete(id);
    }
}


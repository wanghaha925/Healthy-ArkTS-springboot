package com.healthy.server.controller;

import com.healthy.server.entity.HealthyEntity;
import com.healthy.server.service.HealthyService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/healthy")
public class HealthyController {
    private final HealthyService healthyService;

    public HealthyController(HealthyService healthyService) {
        this.healthyService = healthyService;
    }

    @GetMapping
    public List<HealthyEntity> findAll() {
        return healthyService.findAll();
    }

    @GetMapping("/{id}")
    public HealthyEntity findById(@PathVariable Integer id) {
        return healthyService.findById(id);
    }

    @GetMapping("/user/{userId}")
    public HealthyEntity findLatestByUserId(@PathVariable Integer userId) {
        return healthyService.findLatestByUserId(userId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public HealthyEntity create(@RequestBody HealthyEntity healthy) {
        return healthyService.create(healthy);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Integer id) {
        healthyService.delete(id);
    }
}


package com.healthy.server.controller;

import com.healthy.server.entity.SportEntity;
import com.healthy.server.service.SportService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/sports")
public class SportController {
    private final SportService sportService;

    public SportController(SportService sportService) {
        this.sportService = sportService;
    }

    @GetMapping
    public List<SportEntity> findAll() {
        return sportService.findAll();
    }

    @GetMapping("/{id}")
    public SportEntity findById(@PathVariable Integer id) {
        return sportService.findById(id);
    }

    @GetMapping("/user/{userId}")
    public SportEntity findLatestByUserId(@PathVariable Integer userId) {
        return sportService.findLatestByUserId(userId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SportEntity create(@RequestBody SportEntity sport) {
        return sportService.create(sport);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Integer id) {
        sportService.delete(id);
    }
}


package com.healthy.server.controller;

import com.healthy.server.entity.SleepEntity;
import com.healthy.server.service.SleepService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/sleep")
public class SleepController {
    private final SleepService sleepService;

    public SleepController(SleepService sleepService) {
        this.sleepService = sleepService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SleepEntity create(@RequestBody SleepEntity sleep) {
        return sleepService.create(sleep);
    }
}

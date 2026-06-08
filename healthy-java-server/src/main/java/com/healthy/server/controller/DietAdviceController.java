package com.healthy.server.controller;

import com.healthy.server.entity.DietAdviceEntity;
import com.healthy.server.service.DietAdviceService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/diet-advice")
public class DietAdviceController {
    private final DietAdviceService dietAdviceService;

    public DietAdviceController(DietAdviceService dietAdviceService) {
        this.dietAdviceService = dietAdviceService;
    }

    @GetMapping
    public List<DietAdviceEntity> findAll() {
        return dietAdviceService.findAll();
    }

    @GetMapping("/search")
    public List<DietAdviceEntity> search(@RequestParam(required = false, defaultValue = "") String keyword) {
        return dietAdviceService.search(keyword);
    }

    @GetMapping("/stats")
    public List<Map<String, Object>> stats() {
        return dietAdviceService.stats();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DietAdviceEntity create(@RequestBody DietAdviceEntity dietAdvice) {
        return dietAdviceService.create(dietAdvice);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Integer id) {
        dietAdviceService.delete(id);
    }
}

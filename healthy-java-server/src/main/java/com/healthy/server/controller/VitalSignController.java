package com.healthy.server.controller;

import com.healthy.server.entity.VitalSignEntity;
import com.healthy.server.service.VitalSignService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/vital-signs")
public class VitalSignController {
    private final VitalSignService vitalSignService;

    public VitalSignController(VitalSignService vitalSignService) {
        this.vitalSignService = vitalSignService;
    }

    @GetMapping("/user/{userId}")
    public List<VitalSignEntity> findRecentByUserId(@PathVariable Integer userId,
                                                    @RequestParam(value = "limit", required = false) Integer limit) {
        return vitalSignService.findRecentByUserId(userId, limit);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public VitalSignEntity create(@RequestBody VitalSignEntity vitalSign) {
        return vitalSignService.create(vitalSign);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Integer id) {
        vitalSignService.delete(id);
    }
}


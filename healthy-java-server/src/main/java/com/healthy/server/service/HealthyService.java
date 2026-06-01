package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.healthy.server.entity.HealthyEntity;
import com.healthy.server.entity.SleepEntity;
import com.healthy.server.entity.VitalSignEntity;
import com.healthy.server.mapper.HealthyMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;
import java.util.Objects;

@Service
public class HealthyService {
    private static final String PLACEHOLDER = "--";

    private final HealthyMapper healthyMapper;
    private final VitalSignService vitalSignService;
    private final SleepService sleepService;

    public HealthyService(HealthyMapper healthyMapper, VitalSignService vitalSignService, SleepService sleepService) {
        this.healthyMapper = healthyMapper;
        this.vitalSignService = vitalSignService;
        this.sleepService = sleepService;
    }

    public List<HealthyEntity> findAll() {
        QueryWrapper<HealthyEntity> query = new QueryWrapper<>();
        query.orderByDesc("id");
        return healthyMapper.selectList(query);
    }

    public HealthyEntity findById(Integer id) {
        return healthyMapper.selectById(id);
    }

    public HealthyEntity findLatestByUserId(Integer userId) {
        HealthyEntity summary = blankSummary(userId);
        if (userId == null) {
            return summary;
        }

        List<VitalSignEntity> recents = vitalSignService.findRecentByUserId(userId, 50);
        if (!recents.isEmpty()) {
            VitalSignEntity latest = recents.get(0);

            if (latest.getHeart_rate() != null) {
                summary.setHeart_rate(String.valueOf(latest.getHeart_rate()));
            }
            if (latest.getSystolic() != null && latest.getDiastolic() != null) {
                summary.setBlood_pressure(latest.getSystolic() + "/" + latest.getDiastolic());
            }
            if (latest.getSample_time() != null && !latest.getSample_time().isBlank()) {
                summary.setCreate_time(latest.getSample_time());
            }

            List<Integer> heartRates = recents.stream()
                    .map(VitalSignEntity::getHeart_rate)
                    .filter(Objects::nonNull)
                    .toList();
            if (!heartRates.isEmpty()) {
                int maxRate = heartRates.stream().mapToInt(Integer::intValue).max().orElse(0);
                int minRate = heartRates.stream().mapToInt(Integer::intValue).min().orElse(0);
                summary.setMax_rate(String.valueOf(maxRate));
                summary.setState_rate(String.valueOf(minRate));
            }
        }

        SleepEntity latestSleep = sleepService.findLatestByUserId(userId);
        if (latestSleep != null && latestSleep.getDuration_minutes() != null && latestSleep.getDuration_minutes() > 0) {
            summary.setSleep_time(formatSleepDuration(latestSleep.getDuration_minutes()));
        }

        return summary;
    }

    public HealthyEntity create(HealthyEntity healthy) {
        if (healthy.getHeart_rate() == null) {
            healthy.setHeart_rate("");
        }
        if (healthy.getMax_rate() == null) {
            healthy.setMax_rate("");
        }
        if (healthy.getState_rate() == null) {
            healthy.setState_rate("");
        }
        if (healthy.getLactic_acid_valve_heart_rate() == null) {
            healthy.setLactic_acid_valve_heart_rate("");
        }
        if (healthy.getSleep_time() == null) {
            healthy.setSleep_time("");
        }
        if (healthy.getBlood_pressure() == null) {
            healthy.setBlood_pressure("");
        }
        if (healthy.getCreate_time() == null || healthy.getCreate_time().isBlank()) {
            healthy.setCreate_time(Instant.now().toString());
        }
        healthyMapper.insert(healthy);
        return healthyMapper.selectById(healthy.getId());
    }

    public void delete(Integer id) {
        healthyMapper.deleteById(id);
    }

    private HealthyEntity blankSummary(Integer userId) {
        HealthyEntity summary = new HealthyEntity();
        summary.setId(0);
        summary.setUser_id(userId);
        summary.setHeart_rate(PLACEHOLDER);
        summary.setMax_rate(PLACEHOLDER);
        summary.setState_rate(PLACEHOLDER);
        summary.setSleep_time(PLACEHOLDER);
        summary.setBlood_pressure(PLACEHOLDER);
        summary.setCreate_time(Instant.now().toString());
        return summary;
    }

    private static String formatSleepDuration(int minutes) {
        int h = minutes / 60;
        int m = minutes % 60;
        if (h == 0) {
            return m + "分";
        }
        if (m == 0) {
            return h + "小时";
        }
        return h + "小时" + m + "分";
    }
}

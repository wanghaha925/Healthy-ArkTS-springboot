package com.healthy.server.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.healthy.server.entity.UserEntity;
import com.healthy.server.mapper.UserMapper;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;

@Service
public class UserService {
    private final UserMapper userMapper;

    public UserService(UserMapper userMapper) {
        this.userMapper = userMapper;
    }

    public List<UserEntity> findAll() {
        QueryWrapper<UserEntity> query = new QueryWrapper<>();
        query.orderByDesc("id");
        return userMapper.selectList(query);
    }

    public UserEntity findById(Integer id) {
        return userMapper.selectById(id);
    }

    public UserEntity findByPhone(String phone) {
        return userMapper.selectOne(new LambdaQueryWrapper<UserEntity>().eq(UserEntity::getPhone, phone).last("LIMIT 1"));
    }

    public UserEntity findByUsername(String username) {
        return userMapper.selectOne(new LambdaQueryWrapper<UserEntity>().eq(UserEntity::getUsername, username).last("LIMIT 1"));
    }

    public UserEntity create(UserEntity user) {
        if (user.getUsername() == null || user.getPassword() == null || user.getPhone() == null) {
            throw new IllegalArgumentException("username/password/phone is required");
        }
        if (user.getCreate_time() == null || user.getCreate_time().isBlank()) {
            user.setCreate_time(Instant.now().toString());
        }
        userMapper.insert(user);
        return userMapper.selectById(user.getId());
    }

    public void delete(Integer id) {
        userMapper.deleteById(id);
    }
}


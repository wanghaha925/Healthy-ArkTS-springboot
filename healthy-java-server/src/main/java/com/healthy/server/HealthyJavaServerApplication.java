package com.healthy.server;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
@MapperScan("com.healthy.server.mapper")
public class HealthyJavaServerApplication {
    public static void main(String[] args) {
        SpringApplication.run(HealthyJavaServerApplication.class, args);
    }
}


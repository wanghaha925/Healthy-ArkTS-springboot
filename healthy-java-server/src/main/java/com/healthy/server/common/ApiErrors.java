package com.healthy.server.common;

import java.util.Map;

public final class ApiErrors {
    private ApiErrors() {
    }

    public static Map<String, String> message(String msg) {
        return Map.of("message", msg);
    }
}


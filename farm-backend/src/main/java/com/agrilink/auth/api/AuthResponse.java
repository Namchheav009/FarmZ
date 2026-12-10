package com.agrilink.auth.api;

import com.agrilink.auth.domain.Role;

public record AuthResponse(
        String accessToken, String refreshToken, String tokenType, String email, Role role) {}

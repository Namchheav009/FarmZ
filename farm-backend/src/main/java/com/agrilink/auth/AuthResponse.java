package com.agrilink.auth;
public record AuthResponse(String accessToken,String refreshToken,String tokenType,String email,Role role) {}

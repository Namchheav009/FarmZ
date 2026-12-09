package com.agrilink.auth;
import java.util.UUID;
public record UserResponse(UUID id,String email,Role role,String status){public static UserResponse from(User u){return new UserResponse(u.getId(),u.getEmail(),u.getRole(),u.getStatus());}}

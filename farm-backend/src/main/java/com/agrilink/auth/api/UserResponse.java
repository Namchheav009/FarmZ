package com.agrilink.auth.api;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;

import java.util.UUID;

public record UserResponse(UUID id, String email, Role role, String status, String fullName) {
    public static UserResponse from(User u) {
        return new UserResponse(u.getId(), u.getEmail(), u.getRole(), u.getStatus(), u.getFullName());
    }
}

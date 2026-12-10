package com.agrilink.admin.service;

import com.agrilink.auth.api.UserResponse;
import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
public class AdminUserService {
    private final UserRepository users;

    public AdminUserService(UserRepository users) {
        this.users = users;
    }

    @Transactional(readOnly = true)
    public List<UserResponse> list(String email) {
        requireAdmin(email);
        return users.findAll().stream().map(UserResponse::from).toList();
    }

    @Transactional
    public UserResponse setStatus(String adminEmail, UUID id, String status) {
        requireAdmin(adminEmail);
        if (!Set.of("ACTIVE", "INACTIVE").contains(status))
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid account status");
        User user =
                users.findById(id)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "User not found"));
        if (user.getRole() == Role.ADMIN)
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "Administrator accounts cannot be changed here");
        user.setStatus(status);
        return UserResponse.from(user);
    }

    private void requireAdmin(String email) {
        User user =
                users.findByEmailIgnoreCase(email)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
        if (user.getRole() != Role.ADMIN)
            throw new ApiException(HttpStatus.FORBIDDEN, "Administrator access required");
    }
}

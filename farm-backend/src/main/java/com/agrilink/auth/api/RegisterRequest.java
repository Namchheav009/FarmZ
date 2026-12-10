package com.agrilink.auth.api;

import com.agrilink.auth.domain.Role;

import jakarta.validation.constraints.*;

public record RegisterRequest(
        @Email @NotBlank String email,
        @Size(min = 8, max = 72) String password,
        @NotNull Role role) {}

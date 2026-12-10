package com.agrilink.auth.api;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.Sex;

import jakarta.validation.constraints.*;
import java.time.LocalDate;

public record RegisterRequest(
        @Email @NotBlank String email,
        @Size(min = 8, max = 72) String password,
        @NotNull Role role,
        @NotBlank @Size(max = 120) String fullName,
        @PastOrPresent LocalDate dateOfBirth,
        Sex sex) {}

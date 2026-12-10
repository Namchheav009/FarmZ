package com.agrilink.auth.api;

import com.agrilink.auth.domain.Sex;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

public record PersonalDetailsRequest(
        @NotBlank @Size(max = 120) String fullName,
        @PastOrPresent LocalDate dateOfBirth,
        Sex sex) {}

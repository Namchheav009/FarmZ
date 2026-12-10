package com.agrilink.auth.api;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.Sex;
import com.agrilink.auth.domain.User;
import java.time.LocalDate;
import java.util.UUID;

public record AccountResponse(
        UUID id, String email, Role role, String status, String fullName,
        LocalDate dateOfBirth, Sex sex) {
    public static AccountResponse from(User user) {
        return new AccountResponse(user.getId(), user.getEmail(), user.getRole(), user.getStatus(),
                user.getFullName(), user.getDateOfBirth(), user.getSex());
    }
}

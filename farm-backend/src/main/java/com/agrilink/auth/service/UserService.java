package com.agrilink.auth.service;

import com.agrilink.auth.api.ChangePasswordRequest;
import com.agrilink.auth.api.AccountResponse;
import com.agrilink.auth.api.PersonalDetailsRequest;
import com.agrilink.auth.api.UpdateUserRequest;
import com.agrilink.auth.api.UserResponse;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserService {
    private final UserRepository users;
    private final PasswordEncoder encoder;

    public UserService(UserRepository users, PasswordEncoder encoder) {
        this.users = users;
        this.encoder = encoder;
    }

    public AccountResponse me(String email) {
        return AccountResponse.from(find(email));
    }

    @Transactional
    public AccountResponse updatePersonalDetails(String email, PersonalDetailsRequest request) {
        User user = find(email);
        user.updatePersonalDetails(request.fullName(), request.dateOfBirth(), request.sex());
        return AccountResponse.from(user);
    }

    @Transactional
    public UserResponse update(String current, UpdateUserRequest r) {
        User u = find(current);
        if (r.email() != null
                && !r.email().isBlank()
                && !r.email().equalsIgnoreCase(u.getEmail())) {
            if (users.findByEmailIgnoreCase(r.email()).isPresent())
                throw new ApiException(HttpStatus.CONFLICT, "Email is already registered");
            u.changeEmail(r.email());
        }
        return UserResponse.from(u);
    }

    @Transactional
    public void changePassword(String email, ChangePasswordRequest r) {
        User u = find(email);
        if (!encoder.matches(r.currentPassword(), u.getPasswordHash()))
            throw new ApiException(HttpStatus.BAD_REQUEST, "Current password is incorrect");
        u.changePassword(encoder.encode(r.newPassword()));
    }

    private User find(String email) {
        return users.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "User not found"));
    }
}

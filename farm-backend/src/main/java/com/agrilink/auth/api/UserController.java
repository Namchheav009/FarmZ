package com.agrilink.auth.api;

import com.agrilink.auth.service.UserService;

import jakarta.validation.Valid;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/users/me")
public class UserController {
    private final UserService service;

    public UserController(UserService service) {
        this.service = service;
    }

    @GetMapping
    AccountResponse me(Authentication a) {
        return service.me(a.getName());
    }

    @PutMapping("/personal-details")
    AccountResponse personalDetails(Authentication a, @Valid @RequestBody PersonalDetailsRequest r) {
        return service.updatePersonalDetails(a.getName(), r);
    }

    @PatchMapping
    UserResponse update(Authentication a, @Valid @RequestBody UpdateUserRequest r) {
        return service.update(a.getName(), r);
    }

    @PostMapping("/change-password")
    ResponseEntity<Void> password(Authentication a, @Valid @RequestBody ChangePasswordRequest r) {
        service.changePassword(a.getName(), r);
        return ResponseEntity.noContent().build();
    }
}

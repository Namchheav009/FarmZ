package com.agrilink.admin.api;

import com.agrilink.admin.service.AdminUserService;
import com.agrilink.auth.api.UserResponse;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/admin/users")
public class AdminUserController {
    private final AdminUserService service;

    public AdminUserController(AdminUserService service) {
        this.service = service;
    }

    @GetMapping
    List<UserResponse> list(Authentication auth) {
        return service.list(auth.getName());
    }

    @PatchMapping("/{id}/status")
    UserResponse status(Authentication auth, @PathVariable UUID id, @RequestParam String value) {
        return service.setStatus(auth.getName(), id, value);
    }
}

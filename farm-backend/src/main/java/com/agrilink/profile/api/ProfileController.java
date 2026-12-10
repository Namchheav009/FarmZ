package com.agrilink.profile.api;

import com.agrilink.profile.service.ProfileService;

import jakarta.validation.Valid;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/profiles")
public class ProfileController {
    private final ProfileService service;

    public ProfileController(ProfileService service) {
        this.service = service;
    }

    @PutMapping("/farmer")
    FarmerProfileResponse updateFarmer(
            Authentication auth, @Valid @RequestBody FarmerProfileRequest request) {
        return service.farmer(auth.getName(), request);
    }

    @GetMapping("/farmer/{userId}")
    FarmerProfileResponse getFarmer(@PathVariable UUID userId) {
        return service.getFarmer(userId);
    }

    @PutMapping("/buyer")
    BuyerProfileResponse updateBuyer(
            Authentication auth, @Valid @RequestBody BuyerProfileRequest request) {
        return service.buyer(auth.getName(), request);
    }

    @GetMapping("/buyer/{userId}")
    BuyerProfileResponse getBuyer(@PathVariable UUID userId) {
        return service.getBuyer(userId);
    }
}

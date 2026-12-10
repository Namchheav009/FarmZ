package com.agrilink.profile.api;

import com.agrilink.profile.domain.FarmerProfile;

import java.util.UUID;

public record FarmerProfileResponse(UUID userId, String email, String farmName, String location) {
    public static FarmerProfileResponse from(FarmerProfile p) {
        return new FarmerProfileResponse(
                p.getUserId(), p.getUser().getEmail(), p.getFarmName(), p.getLocation());
    }
}

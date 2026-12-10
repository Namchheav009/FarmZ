package com.agrilink.profile.api;

import com.agrilink.profile.domain.BuyerProfile;

import java.util.UUID;

public record BuyerProfileResponse(UUID userId, String email, String buyerName, String buyerType) {
    public static BuyerProfileResponse from(BuyerProfile p) {
        return new BuyerProfileResponse(
                p.getUserId(), p.getUser().getEmail(), p.getBuyerName(), p.getBuyerType());
    }
}

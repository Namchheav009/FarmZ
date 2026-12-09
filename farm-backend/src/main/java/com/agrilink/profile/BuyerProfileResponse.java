package com.agrilink.profile;

import java.util.UUID;

public record BuyerProfileResponse(UUID userId, String email, String buyerName, String buyerType) {
  static BuyerProfileResponse from(BuyerProfile p) { return new BuyerProfileResponse(p.getUserId(), p.getUser().getEmail(), p.getBuyerName(), p.getBuyerType()); }
}

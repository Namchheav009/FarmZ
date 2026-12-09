package com.agrilink.profile;

import java.util.UUID;

public record FarmerProfileResponse(UUID userId, String email, String farmName, String location) {
  static FarmerProfileResponse from(FarmerProfile p) { return new FarmerProfileResponse(p.getUserId(), p.getUser().getEmail(), p.getFarmName(), p.getLocation()); }
}

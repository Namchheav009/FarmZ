package com.agrilink.profile;

import jakarta.validation.constraints.NotBlank;

public record FarmerProfileRequest(@NotBlank String farmName, String location) {}

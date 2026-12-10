package com.agrilink.profile.api;

import jakarta.validation.constraints.NotBlank;

public record FarmerProfileRequest(@NotBlank String farmName, String location) {}

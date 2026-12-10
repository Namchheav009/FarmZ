package com.agrilink.profile.api;

import jakarta.validation.constraints.NotBlank;

public record BuyerProfileRequest(@NotBlank String buyerName, String buyerType) {}

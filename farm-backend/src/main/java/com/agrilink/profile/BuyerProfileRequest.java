package com.agrilink.profile;

import jakarta.validation.constraints.NotBlank;

public record BuyerProfileRequest(@NotBlank String buyerName, String buyerType) {}

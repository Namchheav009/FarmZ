package com.agrilink.order.api;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.util.UUID;

public record CreateOrderRequest(
        @NotNull UUID productId, @NotNull @DecimalMin("0.01") BigDecimal quantity) {}

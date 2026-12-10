package com.agrilink.order.api;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public record DeliveryRequest(
        @NotNull @DecimalMin("0") BigDecimal deliveredQty, @NotNull Boolean confirm) {}

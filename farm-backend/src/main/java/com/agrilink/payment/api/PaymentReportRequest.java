package com.agrilink.payment.api;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public record PaymentReportRequest(
        @NotBlank @Size(max = 120) String reference,
        @NotNull @DecimalMin("0.01") BigDecimal amount,
        @NotBlank @Pattern(regexp = "[A-Z]{3}") String currency) {}

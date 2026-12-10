package com.agrilink.payment.provider;

import java.math.BigDecimal;

public interface PaymentProvider {
    PaymentInstructions createInstructions(
            String orderReference, BigDecimal amount, String currency);

    TrustedTransaction findTrustedTransaction(String reference);

    record TrustedTransaction(String reference, BigDecimal amount, String currency) {}

    record PaymentInstructions(
            String label,
            String reference,
            BigDecimal amount,
            String currency,
            String message,
            boolean testOnly) {}
}

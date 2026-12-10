package com.agrilink.payment.provider;

import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Component
public class MockKhqrPaymentProvider implements PaymentProvider {
    private final Map<String, TrustedTransaction> trustedTransactions = new ConcurrentHashMap<>();

    @Override
    public PaymentInstructions createInstructions(
            String orderReference, BigDecimal amount, String currency) {
        return new PaymentInstructions(
                "TEST ONLY — simulated KHQR",
                "TEST-" + orderReference,
                amount,
                currency,
                "Simulation only. Do not send real money; no payable QR is generated.",
                true);
    }

    @Override
    public TrustedTransaction findTrustedTransaction(String reference) {
        return trustedTransactions.get(reference);
    }

    public void registerTrustedTransaction(String reference, BigDecimal amount, String currency) {
        trustedTransactions.put(reference, new TrustedTransaction(reference, amount, currency));
    }
}

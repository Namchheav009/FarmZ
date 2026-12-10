package com.agrilink.payment.api;

import com.agrilink.payment.provider.PaymentProvider;
import com.agrilink.payment.service.PaymentService;

import jakarta.validation.Valid;

import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/orders/{orderId}")
public class PaymentController {
    private final PaymentService service;

    public PaymentController(PaymentService service) {
        this.service = service;
    }

    @GetMapping("/payment-instructions")
    PaymentProvider.PaymentInstructions instructions(
            Authentication auth, @PathVariable UUID orderId) {
        return service.instructions(orderId, auth.getName());
    }

    @PostMapping("/payments/report")
    PaymentResponse report(
            Authentication auth,
            @PathVariable UUID orderId,
            @Valid @RequestBody PaymentReportRequest request) {
        return service.report(orderId, auth.getName(), request);
    }

    @PostMapping("/payments/{paymentId}/verify")
    @PreAuthorize("hasRole('ADMIN')")
    PaymentResponse verify(@PathVariable UUID paymentId, @RequestParam String trustedReference) {
        return service.verify(paymentId, trustedReference);
    }

    @PostMapping("/payments/{paymentId}/simulate-trusted-test-transaction")
    @PreAuthorize("hasRole('ADMIN')")
    ResponseEntity<Void> simulateTrustedTestTransaction(@PathVariable UUID paymentId) {
        service.createTrustedTestTransaction(paymentId);
        return ResponseEntity.noContent().build();
    }
}

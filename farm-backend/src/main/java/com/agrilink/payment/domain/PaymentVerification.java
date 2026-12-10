package com.agrilink.payment.domain;

import jakarta.persistence.*;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "payment_verifications")
public class PaymentVerification {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "payment_id", nullable = false)
    private Payment payment;

    @Column(name = "trusted_reference")
    private String trustedReference;

    @Column(nullable = false)
    private String outcome;

    @Column(name = "checked_at", nullable = false)
    private Instant checkedAt = Instant.now();

    protected PaymentVerification() {}

    public PaymentVerification(Payment payment, String trustedReference, String outcome) {
        this.payment = payment;
        this.trustedReference = trustedReference;
        this.outcome = outcome;
    }

    public UUID getId() {
        return id;
    }

    public Payment getPayment() {
        return payment;
    }

    public String getTrustedReference() {
        return trustedReference;
    }

    public String getOutcome() {
        return outcome;
    }

    public Instant getCheckedAt() {
        return checkedAt;
    }
}

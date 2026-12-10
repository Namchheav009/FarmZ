package com.agrilink.payment.domain;

import com.agrilink.order.domain.Order;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "payments")
public class Payment {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @Column(nullable = false, unique = true)
    private String reference;

    @Column(nullable = false, precision = 19, scale = 4)
    private BigDecimal amount;

    @org.hibernate.annotations.JdbcTypeCode(java.sql.Types.CHAR)
    @Column(nullable = false, length = 3)
    private String currency;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private PaymentStatus status = PaymentStatus.PENDING;

    @Column(name = "expires_at", nullable = false)
    private Instant expiresAt;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    protected Payment() {}

    public Payment(Order order, String reference, BigDecimal amount, String currency) {
        this.order = order;
        this.reference = reference;
        this.amount = amount;
        this.currency = currency;
        this.expiresAt = Instant.now().plusSeconds(86400);
    }

    public UUID getId() {
        return id;
    }

    public Order getOrder() {
        return order;
    }

    public String getReference() {
        return reference;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public String getCurrency() {
        return currency;
    }

    public PaymentStatus getStatus() {
        return status;
    }

    public Instant getExpiresAt() {
        return expiresAt;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public Instant getUpdatedAt() {
        return updatedAt;
    }

    public void report() {
        if (status == PaymentStatus.PENDING) {
            status = PaymentStatus.REPORTED;
            updatedAt = Instant.now();
        }
    }

    public void verify() {
        status = PaymentStatus.VERIFIED;
        updatedAt = Instant.now();
    }

    public void fail() {
        status = PaymentStatus.FAILED;
        updatedAt = Instant.now();
    }

    public void expire() {
        if (status == PaymentStatus.PENDING || status == PaymentStatus.REPORTED) {
            status = PaymentStatus.EXPIRED;
            updatedAt = Instant.now();
        }
    }
}

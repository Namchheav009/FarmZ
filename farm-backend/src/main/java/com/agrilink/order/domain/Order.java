package com.agrilink.order.domain;

import com.agrilink.auth.domain.User;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.*;

@Entity
@Table(name = "orders")
public class Order {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "buyer_id", nullable = false)
    private User buyer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "farmer_id", nullable = false)
    private User farmer;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private OrderStatus status;

    @org.hibernate.annotations.JdbcTypeCode(java.sql.Types.CHAR)
    @Column(nullable = false, length = 3)
    private String currency;

    @Column(name = "final_total", precision = 19, scale = 4)
    private BigDecimal finalTotal;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    @OneToOne(
            mappedBy = "order",
            cascade = CascadeType.ALL,
            orphanRemoval = true,
            fetch = FetchType.EAGER)
    private OrderItem item;

    protected Order() {}

    public Order(User buyer, User farmer, String currency) {
        this.buyer = buyer;
        this.farmer = farmer;
        this.currency = currency;
        this.status = OrderStatus.REQUESTED;
    }

    public void setItem(OrderItem i) {
        item = i;
        i.setOrder(this);
    }

    public UUID getId() {
        return id;
    }

    public User getBuyer() {
        return buyer;
    }

    public User getFarmer() {
        return farmer;
    }

    public OrderStatus getStatus() {
        return status;
    }

    public String getCurrency() {
        return currency;
    }

    public BigDecimal getFinalTotal() {
        return finalTotal;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public Instant getUpdatedAt() {
        return updatedAt;
    }

    public OrderItem getItem() {
        return item;
    }

    public void accept() {
        require(OrderStatus.REQUESTED);
        status = OrderStatus.ACCEPTED;
    }

    public void decline() {
        require(OrderStatus.REQUESTED);
        status = OrderStatus.DECLINED;
    }

    public void finalizeDelivery() {
        require(OrderStatus.ACCEPTED);
        if (item.getDeliveredQty() == null)
            throw new IllegalStateException("Delivered quantity is required");
        finalTotal = item.getDeliveredQty().multiply(item.getAgreedUnitPrice());
        status = OrderStatus.AWAITING_PAYMENT;
        updatedAt = Instant.now();
    }

    public void cancel() {
        if (status != OrderStatus.REQUESTED && status != OrderStatus.ACCEPTED)
            throw new IllegalStateException("Order cannot be cancelled in status " + status);
        status = OrderStatus.CANCELLED;
        updatedAt = Instant.now();
    }

    public void complete() {
        require(OrderStatus.AWAITING_PAYMENT);
        status = OrderStatus.COMPLETED;
    }

    private void require(OrderStatus expected) {
        if (status != expected)
            throw new IllegalStateException("Invalid order transition from " + status);
    }
}

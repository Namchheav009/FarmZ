package com.agrilink.order.domain;

import com.agrilink.auth.domain.User;

import jakarta.persistence.*;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "order_status_history")
public class OrderStatusHistory {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @Column(name = "previous_status")
    private String previousStatus;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private OrderStatus status;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "actor_id", nullable = false)
    private User actor;

    @Column(length = 500)
    private String reason;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    protected OrderStatusHistory() {}

    public OrderStatusHistory(
            Order order, OrderStatus previous, OrderStatus next, User actor, String reason) {
        this.order = order;
        this.previousStatus = previous == null ? null : previous.name();
        this.status = next;
        this.actor = actor;
        this.reason = reason;
    }

    public UUID getId() {
        return id;
    }

    public Order getOrder() {
        return order;
    }

    public String getPreviousStatus() {
        return previousStatus;
    }

    public OrderStatus getStatus() {
        return status;
    }

    public String getActorEmail() {
        return actor.getEmail();
    }

    public String getReason() {
        return reason;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}

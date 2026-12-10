package com.agrilink.order.domain;

import jakarta.persistence.*;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "deliveries")
public class Delivery {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false, unique = true)
    private Order order;

    @Column(name = "farmer_confirmed_at")
    private Instant farmerConfirmedAt;

    @Column(name = "buyer_confirmed_at")
    private Instant buyerConfirmedAt;

    protected Delivery() {}

    public Delivery(Order order) {
        this.order = order;
    }

    public UUID getId() {
        return id;
    }

    public Order getOrder() {
        return order;
    }

    public Instant getFarmerConfirmedAt() {
        return farmerConfirmedAt;
    }

    public Instant getBuyerConfirmedAt() {
        return buyerConfirmedAt;
    }

    public boolean farmerConfirmed() {
        return farmerConfirmedAt != null;
    }

    public boolean buyerConfirmed() {
        return buyerConfirmedAt != null;
    }

    public void reset() {
        farmerConfirmedAt = null;
        buyerConfirmedAt = null;
    }

    public void confirmFarmer() {
        farmerConfirmedAt = Instant.now();
    }

    public void confirmBuyer() {
        buyerConfirmedAt = Instant.now();
    }
}

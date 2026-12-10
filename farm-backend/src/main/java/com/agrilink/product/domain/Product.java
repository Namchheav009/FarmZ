package com.agrilink.product.domain;

import com.agrilink.auth.domain.User;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "products")
public class Product {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "farmer_id", nullable = false)
    private User farmer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id", nullable = false)
    private com.agrilink.catalog.domain.Category category;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "unit_id", nullable = false)
    private com.agrilink.catalog.domain.Unit unit;

    @Column(nullable = false)
    private String title;

    @Column(nullable = false, precision = 19, scale = 4)
    private BigDecimal price;

    @org.hibernate.annotations.JdbcTypeCode(java.sql.Types.CHAR)
    @Column(nullable = false, length = 3)
    private String currency;

    @Column(name = "available_qty", nullable = false, precision = 19, scale = 4)
    private BigDecimal availableQty;

    @Column(name = "reserved_qty", nullable = false, precision = 19, scale = 4)
    private BigDecimal reservedQty = BigDecimal.ZERO;

    @Column(nullable = false)
    private String status = "ACTIVE";

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    protected Product() {}

    public Product(
            User farmer,
            com.agrilink.catalog.domain.Category category,
            com.agrilink.catalog.domain.Unit unit,
            String title,
            BigDecimal price,
            String currency,
            BigDecimal qty) {
        this.farmer = farmer;
        this.category = category;
        this.unit = unit;
        this.title = title;
        this.price = price;
        this.currency = currency;
        this.availableQty = qty;
    }

    public UUID getId() {
        return id;
    }

    public User getFarmer() {
        return farmer;
    }

    public com.agrilink.catalog.domain.Category getCategory() {
        return category;
    }

    public com.agrilink.catalog.domain.Unit getUnit() {
        return unit;
    }

    public String getTitle() {
        return title;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public String getCurrency() {
        return currency;
    }

    public BigDecimal getAvailableQty() {
        return availableQty;
    }

    public BigDecimal getReservedQty() {
        return reservedQty;
    }

    public String getStatus() {
        return status;
    }

    public void reserve(BigDecimal qty) {
        if (qty.signum() <= 0 || availableQty.compareTo(qty) < 0)
            throw new IllegalArgumentException("Insufficient stock");
        availableQty = availableQty.subtract(qty);
        reservedQty = reservedQty.add(qty);
        updatedAt = Instant.now();
    }

    public void release(BigDecimal qty) {
        availableQty = availableQty.add(qty);
        reservedQty = reservedQty.subtract(qty).max(BigDecimal.ZERO);
        updatedAt = Instant.now();
    }

    public void settleDelivery(BigDecimal accepted, BigDecimal delivered) {
        availableQty = availableQty.add(accepted.subtract(delivered));
        reservedQty = reservedQty.subtract(accepted).max(BigDecimal.ZERO);
        updatedAt = Instant.now();
    }

    public void update(String title, BigDecimal price, BigDecimal qty) {
        this.title = title;
        this.price = price;
        this.availableQty = qty;
        this.updatedAt = Instant.now();
    }

    public void close() {
        this.status = "CLOSED";
        this.updatedAt = Instant.now();
    }

    public void reopen() {
        this.status = "ACTIVE";
        this.updatedAt = Instant.now();
    }
}

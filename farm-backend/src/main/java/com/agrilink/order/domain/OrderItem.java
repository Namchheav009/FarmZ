package com.agrilink.order.domain;

import com.agrilink.product.domain.Product;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.util.UUID;

@Entity
@Table(name = "order_items")
public class OrderItem {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false, unique = true)
    private Order order;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(name = "agreed_unit_price", nullable = false, precision = 19, scale = 4)
    private BigDecimal agreedUnitPrice;

    @Column(name = "requested_qty", nullable = false, precision = 19, scale = 4)
    private BigDecimal requestedQty;

    @Column(name = "accepted_qty", precision = 19, scale = 4)
    private BigDecimal acceptedQty;

    @Column(name = "delivered_qty", precision = 19, scale = 4)
    private BigDecimal deliveredQty;

    @Column(name = "unit_snapshot", nullable = false)
    private String unitSnapshot;

    @Transient private boolean buyerConfirmed;
    @Transient private boolean farmerConfirmed;

    protected OrderItem() {}

    public OrderItem(Product p, BigDecimal qty) {
        product = p;
        requestedQty = qty;
        agreedUnitPrice = p.getPrice();
        unitSnapshot = "kg";
    }

    void setOrder(Order o) {
        order = o;
    }

    public Product getProduct() {
        return product;
    }

    public BigDecimal getRequestedQty() {
        return requestedQty;
    }

    public BigDecimal getAcceptedQty() {
        return acceptedQty;
    }

    public BigDecimal getAgreedUnitPrice() {
        return agreedUnitPrice;
    }

    public String getUnitSnapshot() {
        return unitSnapshot;
    }

    public BigDecimal getDeliveredQty() {
        return deliveredQty;
    }

    public void accept() {
        acceptedQty = requestedQty;
        deliveredQty = requestedQty;
    }

    public void setDeliveredQty(BigDecimal q) {
        if (q.signum() < 0 || acceptedQty == null || q.compareTo(acceptedQty) > 0)
            throw new IllegalArgumentException("Invalid delivered quantity");
        deliveredQty = q;
    }
}

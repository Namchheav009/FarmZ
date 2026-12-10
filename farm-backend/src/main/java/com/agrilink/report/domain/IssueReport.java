package com.agrilink.report.domain;

import com.agrilink.auth.domain.User;
import com.agrilink.order.domain.Order;
import com.agrilink.product.domain.Product;

import jakarta.persistence.*;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "reports")
public class IssueReport {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "reporter_id", nullable = false)
    private User reporter;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "listing_id")
    private Product listing;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id")
    private Order order;

    @Column(nullable = false, length = 1000)
    private String reason;

    @Column(nullable = false, length = 20)
    private String status = "OPEN";

    @Column(name = "resolution_note", length = 1000)
    private String resolutionNote;

    @Column(name = "resolved_at")
    private Instant resolvedAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "resolved_by")
    private User resolvedBy;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    protected IssueReport() {}

    public IssueReport(User reporter, Product listing, Order order, String reason) {
        this.reporter = reporter;
        this.listing = listing;
        this.order = order;
        this.reason = reason;
    }

    public UUID getId() {
        return id;
    }

    public String getReporterEmail() {
        return reporter.getEmail();
    }

    public UUID getListingId() {
        return listing == null ? null : listing.getId();
    }

    public UUID getOrderId() {
        return order == null ? null : order.getId();
    }

    public String getReason() {
        return reason;
    }

    public String getStatus() {
        return status;
    }

    public String getResolutionNote() {
        return resolutionNote;
    }

    public Instant getResolvedAt() {
        return resolvedAt;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public void resolve(User admin, String note) {
        status = "RESOLVED";
        resolutionNote = note;
        resolvedAt = Instant.now();
        resolvedBy = admin;
    }
}

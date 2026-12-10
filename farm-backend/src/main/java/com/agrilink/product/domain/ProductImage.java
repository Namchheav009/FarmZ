package com.agrilink.product.domain;

import jakarta.persistence.*;

import java.util.UUID;

@Entity
@Table(name = "product_images")
public class ProductImage {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(name = "object_key", nullable = false, length = 500)
    private String objectKey;

    @Column(name = "sort_order", nullable = false)
    private int sortOrder;

    @Column(name = "primary_image", nullable = false)
    private boolean primaryImage;

    protected ProductImage() {}

    public ProductImage(Product product, String objectKey, int sortOrder, boolean primaryImage) {
        this.product = product;
        this.objectKey = objectKey;
        this.sortOrder = sortOrder;
        this.primaryImage = primaryImage;
    }

    public UUID getId() {
        return id;
    }

    public Product getProduct() {
        return product;
    }

    public String getObjectKey() {
        return objectKey;
    }

    public int getSortOrder() {
        return sortOrder;
    }

    public boolean isPrimaryImage() {
        return primaryImage;
    }

    public void setPrimaryImage(boolean value) {
        primaryImage = value;
    }
}

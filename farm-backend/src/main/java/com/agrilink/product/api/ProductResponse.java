package com.agrilink.product.api;

import com.agrilink.product.domain.Product;

import java.math.BigDecimal;
import java.util.UUID;

public record ProductResponse(
        UUID id,
        String title,
        BigDecimal price,
        String currency,
        BigDecimal availableQty,
        String status,
        String farmerEmail,
        String category,
        String unit,
        String location) {
    public static ProductResponse from(Product p) {
        String location = null;
        return new ProductResponse(
                p.getId(),
                p.getTitle(),
                p.getPrice(),
                p.getCurrency(),
                p.getAvailableQty(),
                p.getStatus(),
                p.getFarmer().getEmail(),
                p.getCategory().getNameEn(),
                p.getUnit().getCode(),
                location);
    }
}

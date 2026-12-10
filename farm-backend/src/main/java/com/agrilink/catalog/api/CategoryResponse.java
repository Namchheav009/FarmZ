package com.agrilink.catalog.api;

import com.agrilink.catalog.domain.Category;

import java.util.UUID;

public record CategoryResponse(UUID id, String nameKm, String nameEn, boolean active) {
    public static CategoryResponse from(Category c) {
        return new CategoryResponse(c.getId(), c.getNameKm(), c.getNameEn(), c.isActive());
    }
}

package com.agrilink.catalog.service;

import com.agrilink.catalog.api.CatalogRequest;
import com.agrilink.catalog.api.CategoryResponse;
import com.agrilink.catalog.api.UnitResponse;
import com.agrilink.catalog.domain.Category;
import com.agrilink.catalog.domain.Unit;
import com.agrilink.catalog.repository.CategoryRepository;
import com.agrilink.catalog.repository.UnitRepository;
import com.agrilink.common.error.ApiException;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
public class CatalogService {
    private final CategoryRepository categories;
    private final UnitRepository units;

    public CatalogService(CategoryRepository categories, UnitRepository units) {
        this.categories = categories;
        this.units = units;
    }

    public List<CategoryResponse> categories(boolean active) {
        return categories.findAll().stream()
                .filter(c -> !active || c.isActive())
                .map(CategoryResponse::from)
                .toList();
    }

    public List<UnitResponse> units(boolean active) {
        return units.findAll().stream()
                .filter(u -> !active || u.isActive())
                .map(UnitResponse::from)
                .toList();
    }

    @Transactional
    public CategoryResponse createCategory(CatalogRequest r) {
        return CategoryResponse.from(categories.save(new Category(r.nameKm(), r.nameEn())));
    }

    @Transactional
    public UnitResponse createUnit(CatalogRequest r) {
        return UnitResponse.from(units.save(new Unit(r.code(), r.nameKm())));
    }

    @Transactional
    public CategoryResponse updateCategory(UUID id, CatalogRequest r) {
        Category c =
                categories
                        .findById(id)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Category not found"));
        c.update(r.nameKm(), r.nameEn());
        return CategoryResponse.from(c);
    }

    @Transactional
    public UnitResponse updateUnit(UUID id, CatalogRequest r) {
        Unit u =
                units.findById(id)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Unit not found"));
        u.update(r.code(), r.nameKm());
        return UnitResponse.from(u);
    }

    @Transactional
    public void setCategory(UUID id, boolean active) {
        categories
                .findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Category not found"))
                .setActive(active);
    }

    @Transactional
    public void setUnit(UUID id, boolean active) {
        units.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Unit not found"))
                .setActive(active);
    }
}

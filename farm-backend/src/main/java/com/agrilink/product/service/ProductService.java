package com.agrilink.product.service;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.catalog.domain.Category;
import com.agrilink.catalog.domain.Unit;
import com.agrilink.catalog.repository.CategoryRepository;
import com.agrilink.catalog.repository.UnitRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.product.api.ProductRequest;
import com.agrilink.product.api.ProductResponse;
import com.agrilink.product.domain.Product;
import com.agrilink.product.repository.ProductRepository;

import org.springframework.data.domain.*;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.*;

@Service
public class ProductService {
    private final ProductRepository products;
    private final UserRepository users;
    private final CategoryRepository categories;
    private final UnitRepository units;

    public ProductService(
            ProductRepository products,
            UserRepository users,
            CategoryRepository categories,
            UnitRepository units) {
        this.products = products;
        this.users = users;
        this.categories = categories;
        this.units = units;
    }

    @Transactional
    public ProductResponse create(String email, ProductRequest r) {
        User u =
                users.findByEmailIgnoreCase(email)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
        if (u.getRole() != Role.FARMER)
            throw new ApiException(HttpStatus.FORBIDDEN, "Only farmers can create listings");
        Category category =
                categories
                        .findFirstByActiveTrueOrderByNameEnAsc()
                        .orElseThrow(
                                () ->
                                        new ApiException(
                                                HttpStatus.CONFLICT, "No category is configured"));
        Unit unit =
                units.findFirstByActiveTrueOrderByCodeAsc()
                        .orElseThrow(
                                () ->
                                        new ApiException(
                                                HttpStatus.CONFLICT, "No unit is configured"));
        return ProductResponse.from(
                products.save(
                        new Product(
                                u,
                                category,
                                unit,
                                r.title(),
                                r.price(),
                                r.currency(),
                                r.availableQty())));
    }

    @Transactional
    public ProductResponse update(UUID id, String email, ProductRequest r) {
        Product p = owned(id, email);
        p.update(r.title(), r.price(), r.availableQty());
        return ProductResponse.from(p);
    }

    @Transactional
    public void close(UUID id, String email) {
        owned(id, email).close();
    }

    @Transactional(readOnly = true)
    public Page<ProductResponse> browse(
            String q,
            String category,
            BigDecimal minPrice,
            BigDecimal maxPrice,
            BigDecimal minQty,
            boolean availableOnly,
            String sort,
            int page,
            int size) {
        if (page < 0 || size < 1 || size > 50)
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid pagination");
        Sort.Direction direction =
                "asc".equalsIgnoreCase(sort) ? Sort.Direction.ASC : Sort.Direction.DESC;
        String property = "price".equalsIgnoreCase(sort) ? "price" : "createdAt";
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, property));
        return products.search(q, category, minPrice, maxPrice, minQty, availableOnly, pageable)
                .map(ProductResponse::from);
    }

    @Transactional(readOnly = true)
    public ProductResponse get(UUID id) {
        return products.findById(id)
                .map(ProductResponse::from)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Listing not found"));
    }

    @Transactional(readOnly = true)
    public List<ProductResponse> mine(String email) {
        User farmer =
                users.findByEmailIgnoreCase(email)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
        if (farmer.getRole() != Role.FARMER) {
            throw new ApiException(HttpStatus.FORBIDDEN, "Only farmers can manage listings");
        }
        return products.findByFarmerId(farmer.getId()).stream().map(ProductResponse::from).toList();
    }

    private Product owned(UUID id, String email) {
        Product p =
                products.findById(id)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Listing not found"));
        if (!p.getFarmer().getEmail().equalsIgnoreCase(email))
            throw new ApiException(HttpStatus.FORBIDDEN, "Listing is not owned by this user");
        return p;
    }
}

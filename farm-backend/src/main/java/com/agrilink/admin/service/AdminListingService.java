package com.agrilink.admin.service;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.product.api.ProductResponse;
import com.agrilink.product.domain.Product;
import com.agrilink.product.repository.ProductRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
public class AdminListingService {
    private final UserRepository users;
    private final ProductRepository products;

    public AdminListingService(UserRepository users, ProductRepository products) {
        this.users = users;
        this.products = products;
    }

    @Transactional(readOnly = true)
    public List<ProductResponse> list(String email) {
        requireAdmin(email);
        return products.findAll().stream().map(ProductResponse::from).toList();
    }

    @Transactional
    public ProductResponse moderate(String adminEmail, UUID id, String status) {
        requireAdmin(adminEmail);
        if (!Set.of("ACTIVE", "CLOSED").contains(status))
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid listing status");
        Product product =
                products.findById(id)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Listing not found"));
        if ("ACTIVE".equals(status)) product.reopen();
        else product.close();
        return ProductResponse.from(product);
    }

    private void requireAdmin(String email) {
        User user =
                users.findByEmailIgnoreCase(email)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
        if (user.getRole() != Role.ADMIN)
            throw new ApiException(HttpStatus.FORBIDDEN, "Administrator access required");
    }
}

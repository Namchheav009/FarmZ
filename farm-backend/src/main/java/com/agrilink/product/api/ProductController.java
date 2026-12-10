package com.agrilink.product.api;

import com.agrilink.product.service.ProductService;

import jakarta.validation.Valid;

import org.springframework.data.domain.Page;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/listings")
public class ProductController {
    private final ProductService service;

    public ProductController(ProductService service) {
        this.service = service;
    }

    @GetMapping
    Page<ProductResponse> browse(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(required = false) BigDecimal minQty,
            @RequestParam(defaultValue = "false") boolean availableOnly,
            @RequestParam(defaultValue = "newest") String sort,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.browse(
                q, category, minPrice, maxPrice, minQty, availableOnly, sort, page, size);
    }

    @GetMapping("/{id}")
    ProductResponse get(@PathVariable UUID id) {
        return service.get(id);
    }

    @GetMapping("/mine")
    List<ProductResponse> mine(Authentication a) {
        return service.mine(a.getName());
    }

    @PostMapping
    ProductResponse create(Authentication a, @Valid @RequestBody ProductRequest r) {
        return service.create(a.getName(), r);
    }

    @PatchMapping("/{id}")
    ProductResponse update(
            Authentication a, @PathVariable UUID id, @Valid @RequestBody ProductRequest r) {
        return service.update(id, a.getName(), r);
    }

    @PostMapping("/{id}/close")
    void close(Authentication a, @PathVariable UUID id) {
        service.close(id, a.getName());
    }
}

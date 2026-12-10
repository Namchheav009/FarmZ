package com.agrilink.admin.api;

import com.agrilink.admin.service.AdminListingService;
import com.agrilink.product.api.ProductResponse;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/admin/listings")
public class AdminListingController {
    private final AdminListingService service;

    public AdminListingController(AdminListingService service) {
        this.service = service;
    }

    @GetMapping
    List<ProductResponse> list(Authentication auth) {
        return service.list(auth.getName());
    }

    @PatchMapping("/{id}/status")
    ProductResponse moderate(
            Authentication auth, @PathVariable UUID id, @RequestParam String value) {
        return service.moderate(auth.getName(), id, value);
    }
}

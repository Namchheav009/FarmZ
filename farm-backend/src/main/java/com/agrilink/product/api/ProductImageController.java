package com.agrilink.product.api;

import com.agrilink.product.service.ProductImageService;

import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.*;

@RestController
@RequestMapping("/listings/{productId}/images")
public class ProductImageController {
    private final ProductImageService service;

    public ProductImageController(ProductImageService service) {
        this.service = service;
    }

    @GetMapping
    List<ProductImageResponse> list(@PathVariable UUID productId) {
        return service.list(productId);
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    ProductImageResponse upload(
            Authentication auth,
            @PathVariable UUID productId,
            @RequestPart MultipartFile file,
            @RequestParam(defaultValue = "false") boolean primary) {
        return service.upload(productId, auth.getName(), file, primary);
    }

    @PostMapping("/{imageId}/primary")
    ResponseEntity<Void> primary(
            Authentication auth, @PathVariable UUID productId, @PathVariable UUID imageId) {
        service.setPrimary(productId, imageId, auth.getName());
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{imageId}")
    ResponseEntity<Void> delete(
            Authentication auth, @PathVariable UUID productId, @PathVariable UUID imageId) {
        service.delete(productId, imageId, auth.getName());
        return ResponseEntity.noContent().build();
    }
}

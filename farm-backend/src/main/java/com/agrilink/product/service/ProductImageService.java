package com.agrilink.product.service;

import com.agrilink.common.error.ApiException;
import com.agrilink.product.api.ProductImageResponse;
import com.agrilink.product.domain.Product;
import com.agrilink.product.domain.ProductImage;
import com.agrilink.product.repository.ProductImageRepository;
import com.agrilink.product.repository.ProductRepository;
import com.agrilink.storage.StorageService;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.*;

@Service
public class ProductImageService {
    private final ProductRepository products;
    private final ProductImageRepository images;
    private final StorageService storage;

    public ProductImageService(
            ProductRepository products, ProductImageRepository images, StorageService storage) {
        this.products = products;
        this.images = images;
        this.storage = storage;
    }

    @Transactional
    public ProductImageResponse upload(
            UUID productId, String email, MultipartFile file, boolean primary) {
        Product product = owned(productId, email);
        if (file.isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, "Image is empty");
        String extension =
                switch (Objects.requireNonNullElse(file.getContentType(), "")) {
                    case "image/jpeg" -> ".jpg";
                    case "image/png" -> ".png";
                    case "image/webp" -> ".webp";
                    default ->
                            throw new ApiException(
                                    HttpStatus.UNSUPPORTED_MEDIA_TYPE,
                                    "Only JPEG, PNG or WebP images are supported");
                };
        String key = "products/" + productId + "/" + UUID.randomUUID() + extension;
        try {
            storage.store(key, file.getContentType(), file.getSize(), file.getInputStream());
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Unable to read image");
        }
        if (primary) images.clearPrimary(productId);
        ProductImage image =
                images.save(
                        new ProductImage(
                                product,
                                key,
                                images.findByProductIdOrderBySortOrderAsc(productId).size(),
                                primary));
        return ProductImageResponse.from(image);
    }

    @Transactional(readOnly = true)
    public List<ProductImageResponse> list(UUID productId) {
        return images.findByProductIdOrderBySortOrderAsc(productId).stream()
                .map(ProductImageResponse::from)
                .toList();
    }

    @Transactional
    public void setPrimary(UUID productId, UUID imageId, String email) {
        owned(productId, email);
        ProductImage image =
                images.findByIdAndProductId(imageId, productId)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Image not found"));
        images.clearPrimary(productId);
        image.setPrimaryImage(true);
    }

    @Transactional
    public void delete(UUID productId, UUID imageId, String email) {
        owned(productId, email);
        ProductImage image =
                images.findByIdAndProductId(imageId, productId)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Image not found"));
        images.delete(image);
        storage.delete(image.getObjectKey());
    }

    private Product owned(UUID productId, String email) {
        Product p =
                products.findById(productId)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Listing not found"));
        if (!p.getFarmer().getEmail().equalsIgnoreCase(email))
            throw new ApiException(HttpStatus.FORBIDDEN, "Listing is not owned by this user");
        return p;
    }
}

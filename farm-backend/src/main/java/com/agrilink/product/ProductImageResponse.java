package com.agrilink.product;

import java.util.UUID;

public record ProductImageResponse(UUID id, UUID productId, String objectKey, int sortOrder, boolean primaryImage) {
  static ProductImageResponse from(ProductImage image) { return new ProductImageResponse(image.getId(), image.getProduct().getId(), image.getObjectKey(), image.getSortOrder(), image.isPrimaryImage()); } }
}

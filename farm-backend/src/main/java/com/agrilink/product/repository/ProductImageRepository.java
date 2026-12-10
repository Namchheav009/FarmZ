package com.agrilink.product.repository;

import com.agrilink.product.domain.ProductImage;

import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

import java.util.*;

public interface ProductImageRepository extends JpaRepository<ProductImage, UUID> {
    List<ProductImage> findByProductIdOrderBySortOrderAsc(UUID productId);

    Optional<ProductImage> findByIdAndProductId(UUID id, UUID productId);

    @Modifying
    @Query("update ProductImage i set i.primaryImage = false where i.product.id = :productId")
    void clearPrimary(@Param("productId") UUID productId);
}

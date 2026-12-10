package com.agrilink.product.repository;

import com.agrilink.product.domain.Product;

import jakarta.persistence.LockModeType;

import org.springframework.data.domain.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.*;

public interface ProductRepository extends JpaRepository<Product, UUID> {
    @Query(
            "select p from Product p where p.status = 'ACTIVE' and (:q is null or :q = '' or"
                + " lower(p.title) like lower(concat('%', :q, '%'))) and (:category is null or"
                + " lower(p.category.nameEn) = lower(:category)) and (:minPrice is null or p.price"
                + " >= :minPrice) and (:maxPrice is null or p.price <= :maxPrice) and (:minQty is"
                + " null or p.availableQty >= :minQty) and (:availableOnly = false or"
                + " p.availableQty > 0)")
    Page<Product> search(
            @Param("q") String q,
            @Param("category") String category,
            @Param("minPrice") BigDecimal minPrice,
            @Param("maxPrice") BigDecimal maxPrice,
            @Param("minQty") BigDecimal minQty,
            @Param("availableOnly") boolean availableOnly,
            Pageable page);

    Page<Product> findByStatusAndTitleContainingIgnoreCase(
            String status, String title, Pageable page);

    Page<Product> findByStatus(String status, Pageable page);

    List<Product> findByFarmerId(UUID farmerId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select p from Product p where p.id=:id")
    Optional<Product> findByIdForUpdate(@Param("id") UUID id);
}

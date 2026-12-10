package com.agrilink.catalog.repository;

import com.agrilink.catalog.domain.Category;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.*;

public interface CategoryRepository extends JpaRepository<Category, UUID> {
    Optional<Category> findFirstByActiveTrueOrderByNameEnAsc();
}

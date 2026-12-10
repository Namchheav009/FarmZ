package com.agrilink.order.repository;

import com.agrilink.order.domain.Delivery;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.*;

public interface DeliveryRepository extends JpaRepository<Delivery, UUID> {
    Optional<Delivery> findByOrderId(UUID orderId);
}

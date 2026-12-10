package com.agrilink.payment.repository;

import com.agrilink.payment.domain.Payment;

import jakarta.persistence.LockModeType;

import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

import java.util.*;

public interface PaymentRepository extends JpaRepository<Payment, UUID> {
    Optional<Payment> findByReference(String reference);

    Optional<Payment> findByOrderId(UUID orderId);

    List<Payment> findAllByOrderIdIn(Collection<UUID> orderIds);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select p from Payment p where p.id = :id")
    Optional<Payment> findByIdForUpdate(@Param("id") UUID id);

    @Query(
            "select p from Payment p where p.status in"
                    + " (com.agrilink.payment.domain.PaymentStatus.PENDING,"
                    + " com.agrilink.payment.domain.PaymentStatus.REPORTED) and p.expiresAt <="
                    + " CURRENT_TIMESTAMP")
    List<Payment> findExpired();
}

package com.agrilink.payment;

import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import java.util.*;

public interface PaymentRepository extends JpaRepository<Payment, UUID> {
  Optional<Payment> findByReference(String reference);
  Optional<Payment> findByOrderId(UUID orderId);
  @Lock(LockModeType.PESSIMISTIC_WRITE) @Query("select p from Payment p where p.id = :id") Optional<Payment> findByIdForUpdate(@Param("id") UUID id);
  @Query("select p from Payment p where p.status in (com.agrilink.payment.PaymentStatus.PENDING, com.agrilink.payment.PaymentStatus.REPORTED) and p.expiresAt <= CURRENT_TIMESTAMP") List<Payment> findExpired();
}

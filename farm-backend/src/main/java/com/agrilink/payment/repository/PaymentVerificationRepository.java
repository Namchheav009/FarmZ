package com.agrilink.payment.repository;

import com.agrilink.payment.domain.PaymentVerification;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface PaymentVerificationRepository extends JpaRepository<PaymentVerification, UUID> {
    List<PaymentVerification> findByPaymentIdOrderByCheckedAtAsc(UUID paymentId);
}

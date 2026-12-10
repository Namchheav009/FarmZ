package com.agrilink.payment.service;

import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.order.domain.Order;
import com.agrilink.order.domain.OrderStatus;
import com.agrilink.order.repository.OrderRepository;
import com.agrilink.payment.api.PaymentReportRequest;
import com.agrilink.payment.api.PaymentResponse;
import com.agrilink.payment.domain.Payment;
import com.agrilink.payment.domain.PaymentStatus;
import com.agrilink.payment.domain.PaymentVerification;
import com.agrilink.payment.provider.MockKhqrPaymentProvider;
import com.agrilink.payment.provider.PaymentProvider;
import com.agrilink.payment.repository.PaymentRepository;
import com.agrilink.payment.repository.PaymentVerificationRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.*;

@Service
public class PaymentService {
    private final PaymentRepository payments;
    private final PaymentVerificationRepository verifications;
    private final OrderRepository orders;
    private final PaymentProvider provider;

    public PaymentService(
            PaymentRepository payments,
            PaymentVerificationRepository verifications,
            OrderRepository orders,
            UserRepository users,
            PaymentProvider provider) {
        this.payments = payments;
        this.verifications = verifications;
        this.orders = orders;
        this.provider = provider;
    }

    @Transactional
    public PaymentResponse report(UUID orderId, String email, PaymentReportRequest request) {
        Order order =
                orders.findByIdForUpdate(orderId)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Order not found"));
        if (!order.getBuyer().getEmail().equalsIgnoreCase(email))
            throw new ApiException(HttpStatus.FORBIDDEN, "Only the buyer can report payment");
        if (order.getStatus() != OrderStatus.AWAITING_PAYMENT)
            throw new ApiException(HttpStatus.CONFLICT, "Order is not awaiting payment");
        if (payments.findByReference(request.reference()).isPresent()
                || payments.findByOrderId(orderId).isPresent())
            throw new ApiException(
                    HttpStatus.CONFLICT, "Payment already reported or reference already exists");
        if (order.getFinalTotal() == null
                || order.getFinalTotal().compareTo(request.amount()) != 0
                || !order.getCurrency().equals(request.currency()))
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "Reported amount/currency must match the final order total");
        Payment payment =
                new Payment(order, request.reference(), request.amount(), request.currency());
        payment.report();
        return PaymentResponse.from(payments.save(payment));
    }

    @Transactional
    public PaymentResponse verify(UUID id, String trustedReference) {
        Payment payment =
                payments.findByIdForUpdate(id)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Payment not found"));
        if (payment.getStatus() == PaymentStatus.VERIFIED) return PaymentResponse.from(payment);
        if (payment.getExpiresAt().isBefore(Instant.now())) {
            payment.expire();
            verifications.save(new PaymentVerification(payment, trustedReference, "EXPIRED"));
            return PaymentResponse.from(payment);
        }
        PaymentProvider.TrustedTransaction trusted =
                provider.findTrustedTransaction(trustedReference);
        boolean matches =
                trusted != null
                        && payment.getReference().equals(trusted.reference())
                        && payment.getAmount().compareTo(trusted.amount()) == 0
                        && payment.getCurrency().equals(trusted.currency())
                        && payment.getOrder().getFinalTotal() != null
                        && payment.getOrder().getFinalTotal().compareTo(trusted.amount()) == 0
                        && payment.getOrder().getCurrency().equals(trusted.currency());
        verifications.save(
                new PaymentVerification(
                        payment, trustedReference, matches ? "MATCHED" : "MISMATCH"));
        if (!matches) {
            payment.fail();
            return PaymentResponse.from(payment);
        }
        if (payment.getOrder().getStatus() != OrderStatus.AWAITING_PAYMENT)
            throw new ApiException(HttpStatus.CONFLICT, "Order is not awaiting payment completion");
        payment.verify();
        payment.getOrder().complete();
        return PaymentResponse.from(payment);
    }

    @Transactional
    public void createTrustedTestTransaction(UUID id) {
        Payment payment =
                payments.findById(id)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Payment not found"));
        if (!(provider instanceof MockKhqrPaymentProvider mock))
            throw new ApiException(
                    HttpStatus.CONFLICT, "Trusted TEST transaction simulator is disabled");
        Order order = payment.getOrder();
        if (order.getStatus() != OrderStatus.AWAITING_PAYMENT || order.getFinalTotal() == null) {
            throw new ApiException(HttpStatus.CONFLICT, "Order is not awaiting TEST payment");
        }
        PaymentProvider.PaymentInstructions instructions =
                mock.createInstructions(
                        order.getId().toString(), order.getFinalTotal(), order.getCurrency());
        mock.registerTrustedTransaction(
                instructions.reference(), instructions.amount(), instructions.currency());
    }

    @Transactional(readOnly = true)
    public PaymentProvider.PaymentInstructions instructions(UUID orderId, String email) {
        Order order =
                orders.findById(orderId)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Order not found"));
        if (!order.getBuyer().getEmail().equalsIgnoreCase(email))
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "Only the buyer can view payment instructions");
        if (order.getStatus() != OrderStatus.AWAITING_PAYMENT || order.getFinalTotal() == null)
            throw new ApiException(HttpStatus.CONFLICT, "Order is not awaiting payment");
        return provider.createInstructions(
                orderId.toString(), order.getFinalTotal(), order.getCurrency());
    }

    @Transactional
    public int expirePayments() {
        List<Payment> expired = payments.findExpired();
        expired.forEach(Payment::expire);
        return expired.size();
    }
}

package com.agrilink.admin.api;

import com.agrilink.order.domain.Delivery;
import com.agrilink.order.domain.Order;
import com.agrilink.order.domain.OrderStatusHistory;
import com.agrilink.payment.domain.Payment;
import com.agrilink.payment.domain.PaymentVerification;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public final class AdminMonitoringResponse {
    private AdminMonitoringResponse() {}

    public record OrderItem(
            UUID productId,
            BigDecimal requestedQty,
            BigDecimal acceptedQty,
            BigDecimal deliveredQty,
            BigDecimal agreedUnitPrice,
            String unit) {
        public static OrderItem from(com.agrilink.order.domain.OrderItem item) {
            return new OrderItem(
                    item.getProduct().getId(),
                    item.getRequestedQty(),
                    item.getAcceptedQty(),
                    item.getDeliveredQty(),
                    item.getAgreedUnitPrice(),
                    item.getUnitSnapshot());
        }
    }

    public record OrderView(
            UUID id,
            String status,
            String currency,
            BigDecimal finalTotal,
            Instant createdAt,
            Instant updatedAt,
            String buyerEmail,
            String farmerEmail,
            OrderItem item) {
        public static OrderView from(Order order) {
            return new OrderView(
                    order.getId(),
                    order.getStatus().name(),
                    order.getCurrency(),
                    order.getFinalTotal(),
                    order.getCreatedAt(),
                    order.getUpdatedAt(),
                    order.getBuyer().getEmail(),
                    order.getFarmer().getEmail(),
                    OrderItem.from(order.getItem()));
        }
    }

    public record DeliveryView(
            UUID id,
            UUID orderId,
            String orderStatus,
            BigDecimal deliveredQty,
            String currency,
            String buyerEmail,
            String farmerEmail,
            Instant farmerConfirmedAt,
            Instant buyerConfirmedAt) {
        public static DeliveryView from(Delivery delivery) {
            Order order = delivery.getOrder();
            return new DeliveryView(
                    delivery.getId(),
                    order.getId(),
                    order.getStatus().name(),
                    order.getItem().getDeliveredQty(),
                    order.getCurrency(),
                    order.getBuyer().getEmail(),
                    order.getFarmer().getEmail(),
                    delivery.getFarmerConfirmedAt(),
                    delivery.getBuyerConfirmedAt());
        }
    }

    public record OrderHistoryView(
            UUID id,
            UUID orderId,
            String previousStatus,
            String status,
            String changedBy,
            String reason,
            Instant changedAt) {
        public static OrderHistoryView from(OrderStatusHistory history) {
            return new OrderHistoryView(
                    history.getId(),
                    history.getOrder().getId(),
                    history.getPreviousStatus(),
                    history.getStatus().name(),
                    history.getActorEmail(),
                    history.getReason(),
                    history.getCreatedAt());
        }
    }

    public record PaymentView(
            UUID id,
            UUID orderId,
            String reference,
            BigDecimal amount,
            String currency,
            String status,
            Instant expiresAt,
            Instant createdAt,
            Instant updatedAt) {
        public static PaymentView from(Payment payment) {
            return new PaymentView(
                    payment.getId(),
                    payment.getOrder().getId(),
                    payment.getReference(),
                    payment.getAmount(),
                    payment.getCurrency(),
                    payment.getStatus().name(),
                    payment.getExpiresAt(),
                    payment.getCreatedAt(),
                    payment.getUpdatedAt());
        }
    }

    public record VerificationView(
            UUID id,
            UUID paymentId,
            UUID orderId,
            String trustedReference,
            String outcome,
            Instant checkedAt) {
        public static VerificationView from(PaymentVerification verification) {
            return new VerificationView(
                    verification.getId(),
                    verification.getPayment().getId(),
                    verification.getPayment().getOrder().getId(),
                    verification.getTrustedReference(),
                    verification.getOutcome(),
                    verification.getCheckedAt());
        }
    }
}

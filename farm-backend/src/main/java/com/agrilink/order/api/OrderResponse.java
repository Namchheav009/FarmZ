package com.agrilink.order.api;

import com.agrilink.order.domain.Order;
import com.agrilink.order.domain.OrderStatus;
import com.agrilink.payment.domain.PaymentStatus;

import java.math.BigDecimal;
import java.util.UUID;

public record OrderResponse(
        UUID id,
        String status,
        String currency,
        BigDecimal finalTotal,
        BigDecimal requestedQty,
        BigDecimal deliveredQty,
        PaymentStatus paymentStatus) {
    public static OrderResponse from(Order order) {
        return from(order, null);
    }

    public static OrderResponse from(Order order, PaymentStatus paymentStatus) {
        if (paymentStatus == null && order.getStatus() == OrderStatus.AWAITING_PAYMENT) {
            paymentStatus = PaymentStatus.PENDING;
        }
        return new OrderResponse(
                order.getId(),
                order.getStatus().name(),
                order.getCurrency(),
                order.getFinalTotal(),
                order.getItem().getRequestedQty(),
                order.getItem().getDeliveredQty(),
                paymentStatus);
    }
}

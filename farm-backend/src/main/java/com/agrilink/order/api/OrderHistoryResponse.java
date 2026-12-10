package com.agrilink.order.api;

import com.agrilink.order.domain.OrderStatusHistory;

import java.time.Instant;
import java.util.UUID;

public record OrderHistoryResponse(
        UUID id,
        String previousStatus,
        String status,
        String changedBy,
        String reason,
        Instant changedAt) {
    public static OrderHistoryResponse from(OrderStatusHistory h) {
        return new OrderHistoryResponse(
                h.getId(),
                h.getPreviousStatus(),
                h.getStatus().name(),
                h.getActorEmail(),
                h.getReason(),
                h.getCreatedAt());
    }
}

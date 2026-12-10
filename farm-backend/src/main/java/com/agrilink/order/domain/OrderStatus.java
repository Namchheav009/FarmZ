package com.agrilink.order.domain;

public enum OrderStatus {
    REQUESTED,
    ACCEPTED,
    DECLINED,
    DELIVERED,
    AWAITING_PAYMENT,
    COMPLETED,
    CANCELLED
}

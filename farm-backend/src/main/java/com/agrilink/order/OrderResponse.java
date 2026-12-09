package com.agrilink.order;
import java.math.BigDecimal; import java.util.UUID;
public record OrderResponse(UUID id,String status,String currency,BigDecimal finalTotal,BigDecimal requestedQty,BigDecimal deliveredQty) { static OrderResponse from(Order o){return new OrderResponse(o.getId(),o.getStatus().name(),o.getCurrency(),o.getFinalTotal(),o.getItem().getRequestedQty(),o.getItem().getDeliveredQty());} }

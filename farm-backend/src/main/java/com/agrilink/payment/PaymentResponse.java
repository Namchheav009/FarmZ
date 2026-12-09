package com.agrilink.payment;
import java.math.BigDecimal; import java.util.UUID;
public record PaymentResponse(UUID id,UUID orderId,String reference,BigDecimal amount,String currency,PaymentStatus status){static PaymentResponse from(Payment p){return new PaymentResponse(p.getId(),p.getOrder().getId(),p.getReference(),p.getAmount(),p.getCurrency(),p.getStatus());}}

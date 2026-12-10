package com.agrilink.admin.api;

import com.agrilink.admin.service.AdminMonitoringService;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin")
@PreAuthorize("hasRole('ADMIN')")
public class AdminMonitoringController {
    private final AdminMonitoringService service;

    public AdminMonitoringController(AdminMonitoringService service) {
        this.service = service;
    }

    @GetMapping("/orders")
    public List<AdminMonitoringResponse.OrderView> orders(Authentication auth) {
        return service.orders(auth.getName());
    }

    @GetMapping("/orders/{orderId}")
    public AdminMonitoringResponse.OrderView order(
            Authentication auth, @PathVariable java.util.UUID orderId) {
        return service.order(auth.getName(), orderId);
    }

    @GetMapping("/orders/{orderId}/history")
    public List<AdminMonitoringResponse.OrderHistoryView> orderHistory(
            Authentication auth, @PathVariable java.util.UUID orderId) {
        return service.orderHistory(auth.getName(), orderId);
    }

    @GetMapping("/orders/deliveries")
    public List<AdminMonitoringResponse.DeliveryView> deliveries(Authentication auth) {
        return service.deliveries(auth.getName());
    }

    @GetMapping("/deliveries")
    public List<AdminMonitoringResponse.DeliveryView> legacyDeliveries(Authentication auth) {
        return service.deliveries(auth.getName());
    }

    @GetMapping("/payments")
    public List<AdminMonitoringResponse.PaymentView> payments(Authentication auth) {
        return service.payments(auth.getName());
    }

    @GetMapping("/payments/{paymentId}")
    public AdminMonitoringResponse.PaymentView payment(
            Authentication auth, @PathVariable java.util.UUID paymentId) {
        return service.payment(auth.getName(), paymentId);
    }

    @GetMapping("/payments/verifications")
    public List<AdminMonitoringResponse.VerificationView> verifications(Authentication auth) {
        return service.verifications(auth.getName());
    }

    @PostMapping("/payments/{paymentId}/verify")
    public com.agrilink.payment.api.PaymentResponse verify(
            Authentication auth,
            @PathVariable java.util.UUID paymentId,
            @RequestParam String trustedReference) {
        return service.verifyPayment(auth.getName(), paymentId, trustedReference);
    }
}

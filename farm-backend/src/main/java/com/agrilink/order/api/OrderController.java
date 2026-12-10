package com.agrilink.order.api;

import com.agrilink.order.service.OrderService;

import jakarta.validation.Valid;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/orders")
public class OrderController {
    private final OrderService service;

    public OrderController(OrderService service) {
        this.service = service;
    }

    @PostMapping
    OrderResponse create(Authentication a, @Valid @RequestBody CreateOrderRequest r) {
        return service.create(a.getName(), r);
    }

    @GetMapping
    List<OrderResponse> list(Authentication a) {
        return service.list(a.getName());
    }

    @GetMapping("/{id}")
    OrderResponse get(Authentication a, @PathVariable UUID id) {
        return service.get(id, a.getName());
    }

    @PostMapping("/{id}/accept")
    OrderResponse accept(Authentication a, @PathVariable UUID id) {
        return service.accept(id, a.getName());
    }

    @PostMapping("/{id}/decline")
    OrderResponse decline(Authentication a, @PathVariable UUID id) {
        return service.decline(id, a.getName());
    }

    @PostMapping("/{id}/cancel")
    OrderResponse cancel(Authentication a, @PathVariable UUID id) {
        return service.cancel(id, a.getName());
    }

    @PostMapping("/{id}/delivery/confirm")
    OrderResponse delivery(
            Authentication a, @PathVariable UUID id, @Valid @RequestBody DeliveryRequest r) {
        return service.confirm(id, a.getName(), r);
    }

    @GetMapping("/{id}/history")
    List<OrderHistoryResponse> history(Authentication a, @PathVariable UUID id) {
        return service.history(id, a.getName());
    }
}

package com.agrilink.dashboard.service;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.dashboard.api.DashboardResponse;
import com.agrilink.dashboard.api.FarmerSalesResponse;
import com.agrilink.order.domain.Order;
import com.agrilink.order.domain.OrderStatus;
import com.agrilink.order.repository.OrderRepository;
import com.agrilink.payment.domain.PaymentStatus;
import com.agrilink.payment.repository.PaymentRepository;
import com.agrilink.product.repository.ProductRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class DashboardService {
    private final UserRepository users;
    private final ProductRepository products;
    private final OrderRepository orders;
    private final PaymentRepository payments;

    public DashboardService(
            UserRepository users,
            ProductRepository products,
            OrderRepository orders,
            PaymentRepository payments) {
        this.users = users;
        this.products = products;
        this.orders = orders;
        this.payments = payments;
    }

    @Transactional(readOnly = true)
    public DashboardResponse admin(String email) {
        User admin = user(email);
        if (admin.getRole() != Role.ADMIN)
            throw new ApiException(HttpStatus.FORBIDDEN, "Administrator access required");
        var allOrders = orders.findAll();
        var verified =
                payments.findAll().stream()
                        .filter(p -> p.getStatus() == PaymentStatus.VERIFIED)
                        .toList();
        Map<String, Long> statuses =
                allOrders.stream()
                        .collect(
                                Collectors.groupingBy(
                                        o -> o.getStatus().name(), Collectors.counting()));
        return new DashboardResponse(
                users.count(),
                users.findAll().stream().filter(u -> u.getRole() == Role.FARMER).count(),
                users.findAll().stream().filter(u -> u.getRole() == Role.BUYER).count(),
                products.findByStatus(
                                "ACTIVE", org.springframework.data.domain.PageRequest.of(0, 1))
                        .getTotalElements(),
                allOrders.size(),
                allOrders.stream().filter(o -> o.getStatus() == OrderStatus.COMPLETED).count(),
                payments.findAll().stream()
                        .filter(p -> p.getStatus() == PaymentStatus.REPORTED)
                        .count(),
                verified.size(),
                verified.stream().map(p -> p.getAmount()).reduce(BigDecimal.ZERO, BigDecimal::add),
                statuses);
    }

    @Transactional(readOnly = true)
    public FarmerSalesResponse farmer(String email) {
        User farmer = user(email);
        if (farmer.getRole() != Role.FARMER)
            throw new ApiException(HttpStatus.FORBIDDEN, "Farmer access required");
        var farmerOrders =
                orders.findByBuyerIdOrFarmerId(farmer.getId(), farmer.getId()).stream()
                        .filter(o -> o.getFarmer().getId().equals(farmer.getId()))
                        .toList();
        var farmerPayments =
                payments.findAll().stream()
                        .filter(p -> p.getOrder().getFarmer().getId().equals(farmer.getId()))
                        .toList();
        BigDecimal verified =
                farmerPayments.stream()
                        .filter(p -> p.getStatus() == PaymentStatus.VERIFIED)
                        .map(p -> p.getAmount())
                        .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal outstanding =
                farmerOrders.stream()
                        .filter(o -> o.getStatus() == OrderStatus.AWAITING_PAYMENT)
                        .map(o -> o.getFinalTotal() == null ? BigDecimal.ZERO : o.getFinalTotal())
                        .reduce(BigDecimal.ZERO, BigDecimal::add);
        var recent =
                farmerOrders.stream()
                        .sorted(Comparator.comparing(Order::getCreatedAt).reversed())
                        .limit(20)
                        .map(
                                o ->
                                        new FarmerSalesResponse.RecentTransaction(
                                                o.getId(),
                                                o.getStatus().name(),
                                                o.getFinalTotal(),
                                                o.getCurrency()))
                        .toList();
        return new FarmerSalesResponse(
                verified,
                outstanding,
                farmerOrders.stream().filter(o -> o.getStatus() == OrderStatus.COMPLETED).count(),
                recent);
    }

    private User user(String email) {
        return users.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
    }
}

package com.agrilink.order.service;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.order.api.CreateOrderRequest;
import com.agrilink.order.api.DeliveryRequest;
import com.agrilink.order.api.OrderHistoryResponse;
import com.agrilink.order.api.OrderResponse;
import com.agrilink.order.domain.Delivery;
import com.agrilink.order.domain.Order;
import com.agrilink.order.domain.OrderItem;
import com.agrilink.order.domain.OrderStatus;
import com.agrilink.order.domain.OrderStatusHistory;
import com.agrilink.order.repository.DeliveryRepository;
import com.agrilink.order.repository.OrderRepository;
import com.agrilink.order.repository.OrderStatusHistoryRepository;
import com.agrilink.payment.domain.Payment;
import com.agrilink.payment.domain.PaymentStatus;
import com.agrilink.payment.repository.PaymentRepository;
import com.agrilink.product.domain.Product;
import com.agrilink.product.repository.ProductRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
public class OrderService {
    private final OrderRepository orders;
    private final UserRepository users;
    private final ProductRepository products;
    private final DeliveryRepository deliveries;
    private final OrderStatusHistoryRepository history;
    private final PaymentRepository payments;

    public OrderService(
            OrderRepository orders,
            UserRepository users,
            ProductRepository products,
            DeliveryRepository deliveries,
            OrderStatusHistoryRepository history,
            PaymentRepository payments) {
        this.orders = orders;
        this.users = users;
        this.products = products;
        this.deliveries = deliveries;
        this.history = history;
        this.payments = payments;
    }

    @Transactional
    public OrderResponse create(String email, CreateOrderRequest request) {
        User buyer = user(email);
        if (buyer.getRole() != Role.BUYER)
            throw new ApiException(HttpStatus.FORBIDDEN, "Only buyers can create orders");
        Product product =
                products.findById(request.productId())
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "Listing not found"));
        if (!"ACTIVE".equals(product.getStatus()))
            throw new ApiException(HttpStatus.CONFLICT, "Listing is not active");
        Order order = new Order(buyer, product.getFarmer(), product.getCurrency());
        order.setItem(new OrderItem(product, request.quantity()));
        Order saved = orders.save(order);
        record(saved, null, OrderStatus.REQUESTED, buyer, null);
        return OrderResponse.from(saved);
    }

    @Transactional
    public OrderResponse accept(UUID id, String email) {
        Order order = owned(orders.findByIdForUpdate(id), email, Role.FARMER);
        Product product =
                products.findByIdForUpdate(order.getItem().getProduct().getId()).orElseThrow();
        try {
            product.reserve(order.getItem().getRequestedQty());
            OrderStatus previous = order.getStatus();
            order.getItem().accept();
            order.accept();
            record(order, previous, order.getStatus(), user(email), null);
            return OrderResponse.from(order);
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.CONFLICT, e.getMessage());
        }
    }

    @Transactional
    public OrderResponse decline(UUID id, String email) {
        Order order = owned(orders.findByIdForUpdate(id), email, Role.FARMER);
        OrderStatus previous = order.getStatus();
        order.decline();
        record(order, previous, order.getStatus(), user(email), null);
        return OrderResponse.from(order);
    }

    @Transactional
    public OrderResponse cancel(UUID id, String email) {
        Order order = owned(orders.findByIdForUpdate(id), email, null);
        boolean reserved = order.getStatus() == OrderStatus.ACCEPTED;
        if (reserved) {
            Product product =
                    products.findByIdForUpdate(order.getItem().getProduct().getId()).orElseThrow();
            product.release(order.getItem().getRequestedQty());
        }
        OrderStatus previous = order.getStatus();
        order.cancel();
        record(order, previous, order.getStatus(), user(email), null);
        return OrderResponse.from(order);
    }

    @Transactional
    public OrderResponse confirm(UUID id, String email, DeliveryRequest request) {
        Order order = owned(orders.findByIdForUpdate(id), email, null);
        if (order.getStatus() != OrderStatus.ACCEPTED)
            throw new ApiException(HttpStatus.CONFLICT, "Order is not awaiting delivery");
        Delivery delivery =
                deliveries.findByOrderId(id).orElseGet(() -> deliveries.save(new Delivery(order)));
        if (request.deliveredQty() != null) {
            if (order.getItem().getDeliveredQty() == null
                    || order.getItem().getDeliveredQty().compareTo(request.deliveredQty()) != 0)
                delivery.reset();
            order.getItem().setDeliveredQty(request.deliveredQty());
        }
        if (request.confirm() && order.getFarmer().getEmail().equalsIgnoreCase(email))
            delivery.confirmFarmer();
        if (request.confirm() && order.getBuyer().getEmail().equalsIgnoreCase(email))
            delivery.confirmBuyer();
        if (delivery.farmerConfirmed() && delivery.buyerConfirmed()) {
            Product product =
                    products.findByIdForUpdate(order.getItem().getProduct().getId()).orElseThrow();
            product.settleDelivery(
                    order.getItem().getAcceptedQty(), order.getItem().getDeliveredQty());
            OrderStatus previous = order.getStatus();
            order.finalizeDelivery();
            record(
                    order,
                    previous,
                    order.getStatus(),
                    user(email),
                    "Both parties confirmed delivery quantity");
        }
        return OrderResponse.from(order);
    }

    @Transactional(readOnly = true)
    public OrderResponse get(UUID id, String email) {
        Order order = owned(orders.findById(id), email, null);
        return OrderResponse.from(
                order, payments.findByOrderId(id).map(Payment::getStatus).orElse(null));
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> list(String email) {
        User current = user(email);
        var partyOrders = orders.findByBuyerIdOrFarmerId(current.getId(), current.getId());
        if (partyOrders.isEmpty()) return List.of();
        var ids = partyOrders.stream().map(Order::getId).toList();
        Map<UUID, PaymentStatus> statuses = new HashMap<>();
        payments.findAllByOrderIdIn(ids)
                .forEach(payment -> statuses.put(payment.getOrder().getId(), payment.getStatus()));
        return partyOrders.stream()
                .map(order -> OrderResponse.from(order, statuses.get(order.getId())))
                .toList();
    }

    @Transactional(readOnly = true)
    public List<OrderHistoryResponse> history(UUID id, String email) {
        owned(orders.findById(id), email, null);
        return history.findByOrderIdOrderByCreatedAtAsc(id).stream()
                .map(OrderHistoryResponse::from)
                .toList();
    }

    private void record(
            Order order, OrderStatus previous, OrderStatus next, User actor, String reason) {
        history.save(new OrderStatusHistory(order, previous, next, actor, reason));
    }

    private User user(String email) {
        return users.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
    }

    private Order owned(Optional<Order> result, String email, Role required) {
        Order order =
                result.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Order not found"));
        boolean party =
                order.getBuyer().getEmail().equalsIgnoreCase(email)
                        || order.getFarmer().getEmail().equalsIgnoreCase(email);
        if (!party || (required != null && !order.getFarmer().getEmail().equalsIgnoreCase(email)))
            throw new ApiException(HttpStatus.FORBIDDEN, "Order is not accessible");
        return order;
    }
}

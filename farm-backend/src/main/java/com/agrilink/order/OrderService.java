package com.agrilink.order;

import com.agrilink.auth.*;
import com.agrilink.common.ApiException;
import com.agrilink.delivery.*;
import com.agrilink.product.*;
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

  public OrderService(OrderRepository orders, UserRepository users, ProductRepository products,
                      DeliveryRepository deliveries, OrderStatusHistoryRepository history) {
    this.orders = orders; this.users = users; this.products = products;
    this.deliveries = deliveries; this.history = history;
  }

  @Transactional
  public OrderResponse create(String email, CreateOrderRequest request) {
    User buyer = user(email);
    if (buyer.getRole() != Role.BUYER) throw new ApiException(HttpStatus.FORBIDDEN, "Only buyers can create orders");
    Product product = products.findById(request.productId()).orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Listing not found"));
    if (!"ACTIVE".equals(product.getStatus())) throw new ApiException(HttpStatus.CONFLICT, "Listing is not active");
    Order order = new Order(buyer, product.getFarmer(), product.getCurrency());
    order.setItem(new OrderItem(product, request.quantity()));
    Order saved = orders.save(order);
    record(saved, null, OrderStatus.REQUESTED, buyer, null);
    return OrderResponse.from(saved);
  }

  @Transactional
  public OrderResponse accept(UUID id, String email) {
    Order order = owned(id, email, Role.FARMER);
    Product product = products.findByIdForUpdate(order.getItem().getProduct().getId()).orElseThrow();
    try {
      product.reserve(order.getItem().getRequestedQty());
      OrderStatus previous = order.getStatus();
      order.getItem().accept(); order.accept();
      record(order, previous, order.getStatus(), user(email), null);
      return OrderResponse.from(order);
    } catch (IllegalArgumentException e) {
      throw new ApiException(HttpStatus.CONFLICT, e.getMessage());
    }
  }

  @Transactional
  public OrderResponse decline(UUID id, String email) {
    Order order = owned(id, email, Role.FARMER);
    OrderStatus previous = order.getStatus(); order.decline();
    record(order, previous, order.getStatus(), user(email), null);
    return OrderResponse.from(order);
  }

  @Transactional
  public OrderResponse cancel(UUID id, String email) {
    Order order = owned(id, email, null);
    boolean reserved = order.getStatus() == OrderStatus.ACCEPTED;
    if (reserved) {
      Product product = products.findByIdForUpdate(order.getItem().getProduct().getId()).orElseThrow();
      product.release(order.getItem().getRequestedQty());
    }
    OrderStatus previous = order.getStatus(); order.cancel();
    record(order, previous, order.getStatus(), user(email), null);
    return OrderResponse.from(order);
  }

  @Transactional
  public OrderResponse confirm(UUID id, String email, DeliveryRequest request) {
    Order order = owned(id, email, null);
    if (order.getStatus() != OrderStatus.ACCEPTED) throw new ApiException(HttpStatus.CONFLICT, "Order is not awaiting delivery");
    Delivery delivery = deliveries.findByOrderId(id).orElseGet(() -> deliveries.save(new Delivery(order)));
    if (request.deliveredQty() != null) {
      if (order.getItem().getDeliveredQty() == null || order.getItem().getDeliveredQty().compareTo(request.deliveredQty()) != 0) delivery.reset();
      order.getItem().setDeliveredQty(request.deliveredQty());
    }
    if (request.confirm() && order.getFarmer().getEmail().equalsIgnoreCase(email)) delivery.confirmFarmer();
    if (request.confirm() && order.getBuyer().getEmail().equalsIgnoreCase(email)) delivery.confirmBuyer();
    if (delivery.farmerConfirmed() && delivery.buyerConfirmed()) {
      OrderStatus previous = order.getStatus(); order.finalizeDelivery();
      record(order, previous, order.getStatus(), user(email), "Both parties confirmed delivery quantity");
    }
    return OrderResponse.from(order);
  }

  @Transactional(readOnly = true)
  public OrderResponse get(UUID id, String email) { return OrderResponse.from(owned(id, email, null)); }

  @Transactional(readOnly = true)
  public List<OrderResponse> list(String email) {
    User current = user(email);
    return orders.findByBuyerIdOrFarmerId(current.getId(), current.getId()).stream().map(OrderResponse::from).toList();
  }

  @Transactional(readOnly = true)
  public List<OrderHistoryResponse> history(UUID id, String email) {
    owned(id, email, null);
    return history.findByOrderIdOrderByCreatedAtAsc(id).stream().map(OrderHistoryResponse::from).toList();
  }

  private void record(Order order, OrderStatus previous, OrderStatus next, User actor, String reason) {
    history.save(new OrderStatusHistory(order, previous, next, actor, reason));
  }
  private User user(String email) { return users.findByEmailIgnoreCase(email).orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found")); }
  private Order owned(UUID id, String email, Role required) {
    Order order = orders.findById(id).orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Order not found"));
    boolean party = order.getBuyer().getEmail().equalsIgnoreCase(email) || order.getFarmer().getEmail().equalsIgnoreCase(email);
    if (!party || (required != null && !order.getFarmer().getEmail().equalsIgnoreCase(email))) throw new ApiException(HttpStatus.FORBIDDEN, "Order is not accessible");
    return order;
  }
}

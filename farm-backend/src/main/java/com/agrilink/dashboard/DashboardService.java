package com.agrilink.dashboard;

import com.agrilink.auth.*;
import com.agrilink.common.ApiException;
import com.agrilink.order.*;
import com.agrilink.payment.PaymentRepository;
import com.agrilink.payment.PaymentStatus;
import com.agrilink.product.ProductRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class DashboardService {
  private final UserRepository users; private final ProductRepository products; private final OrderRepository orders; private final PaymentRepository payments;
  public DashboardService(UserRepository users, ProductRepository products, OrderRepository orders, PaymentRepository payments) { this.users = users; this.products = products; this.orders = orders; this.payments = payments; }
  @Transactional(readOnly = true)
  public DashboardResponse admin(String email) {
    User admin = user(email); if (admin.getRole() != Role.ADMIN) throw new ApiException(HttpStatus.FORBIDDEN, "Administrator access required");
    var allOrders = orders.findAll(); var verified = payments.findAll().stream().filter(p -> p.getStatus() == PaymentStatus.VERIFIED).toList();
    Map<String, Long> statuses = allOrders.stream().collect(Collectors.groupingBy(o -> o.getStatus().name(), Collectors.counting()));
    return new DashboardResponse(users.count(), users.findAll().stream().filter(u -> u.getRole() == Role.FARMER).count(), users.findAll().stream().filter(u -> u.getRole() == Role.BUYER).count(), products.findByStatus("ACTIVE", org.springframework.data.domain.PageRequest.of(0, 1)).getTotalElements(), allOrders.size(), allOrders.stream().filter(o -> o.getStatus() == OrderStatus.COMPLETED).count(), payments.findAll().stream().filter(p -> p.getStatus() == PaymentStatus.REPORTED).count(), verified.size(), verified.stream().map(p -> p.getAmount()).reduce(BigDecimal.ZERO, BigDecimal::add), statuses);
  }
  @Transactional(readOnly = true)
  public FarmerSalesResponse farmer(String email) {
    User farmer = user(email); if (farmer.getRole() != Role.FARMER) throw new ApiException(HttpStatus.FORBIDDEN, "Farmer access required");
    var farmerOrders = orders.findByBuyerIdOrFarmerId(farmer.getId(), farmer.getId()).stream().filter(o -> o.getFarmer().getId().equals(farmer.getId())).toList();
    var farmerPayments = payments.findAll().stream().filter(p -> p.getOrder().getFarmer().getId().equals(farmer.getId())).toList();
    BigDecimal verified = farmerPayments.stream().filter(p -> p.getStatus() == PaymentStatus.VERIFIED).map(p -> p.getAmount()).reduce(BigDecimal.ZERO, BigDecimal::add);
    BigDecimal outstanding = farmerOrders.stream().filter(o -> o.getStatus() == OrderStatus.AWAITING_PAYMENT).map(o -> o.getFinalTotal() == null ? BigDecimal.ZERO : o.getFinalTotal()).reduce(BigDecimal.ZERO, BigDecimal::add);
    var recent = farmerOrders.stream().limit(20).map(o -> new FarmerSalesResponse.RecentTransaction(o.getId(), o.getStatus().name(), o.getFinalTotal(), o.getCurrency())).toList();
    return new FarmerSalesResponse(verified, outstanding, farmerOrders.stream().filter(o -> o.getStatus() == OrderStatus.COMPLETED).count(), recent);
  }
  private User user(String email) { return users.findByEmailIgnoreCase(email).orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found")); }
}

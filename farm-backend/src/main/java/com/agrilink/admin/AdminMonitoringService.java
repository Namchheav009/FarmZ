package com.agrilink.admin;

import com.agrilink.auth.Role;
import com.agrilink.auth.User;
import com.agrilink.auth.UserRepository;
import com.agrilink.common.ApiException;
import com.agrilink.delivery.DeliveryRepository;
import com.agrilink.order.OrderRepository;
import com.agrilink.order.OrderStatusHistoryRepository;
import com.agrilink.payment.PaymentRepository;
import com.agrilink.payment.PaymentVerificationRepository;
import com.agrilink.payment.PaymentService;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.UUID;

@Service
public class AdminMonitoringService {
  private final UserRepository users;
  private final OrderRepository orders;
  private final OrderStatusHistoryRepository history;
  private final DeliveryRepository deliveries;
  private final PaymentRepository payments;
  private final PaymentVerificationRepository verifications;
  private final PaymentService paymentService;

  public AdminMonitoringService(UserRepository users, OrderRepository orders,
      OrderStatusHistoryRepository history, DeliveryRepository deliveries, PaymentRepository payments,
      PaymentVerificationRepository verifications, PaymentService paymentService) {
    this.users = users;
    this.orders = orders;
    this.history = history;
    this.deliveries = deliveries;
    this.payments = payments;
    this.verifications = verifications;
    this.paymentService = paymentService;
  }

  @Transactional(readOnly = true)
  public AdminMonitoringResponse.OrderView order(String email, UUID id) {
    requireAdmin(email);
    return orders.findById(id).map(AdminMonitoringResponse.OrderView::from)
        .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Order not found"));
  }

  @Transactional(readOnly = true)
  public List<AdminMonitoringResponse.OrderHistoryView> orderHistory(String email, UUID id) {
    requireAdmin(email);
    if (!orders.existsById(id)) throw new ApiException(HttpStatus.NOT_FOUND, "Order not found");
    return history.findByOrderIdOrderByCreatedAtAsc(id).stream()
        .map(AdminMonitoringResponse.OrderHistoryView::from).toList();
  }

  @Transactional(readOnly = true)
  public AdminMonitoringResponse.PaymentView payment(String email, UUID id) {
    requireAdmin(email);
    return payments.findById(id).map(AdminMonitoringResponse.PaymentView::from)
        .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Payment not found"));
  }

  @Transactional
  public com.agrilink.payment.PaymentResponse verifyPayment(String email, UUID id, String trustedReference) {
    requireAdmin(email);
    return paymentService.verify(id, trustedReference);
  }

  @Transactional(readOnly = true)
  public List<AdminMonitoringResponse.OrderView> orders(String email) {
    requireAdmin(email);
    return orders.findAll().stream().map(AdminMonitoringResponse.OrderView::from).toList();
  }

  @Transactional(readOnly = true)
  public List<AdminMonitoringResponse.DeliveryView> deliveries(String email) {
    requireAdmin(email);
    return deliveries.findAll().stream().map(AdminMonitoringResponse.DeliveryView::from).toList();
  }

  @Transactional(readOnly = true)
  public List<AdminMonitoringResponse.PaymentView> payments(String email) {
    requireAdmin(email);
    return payments.findAll().stream().map(AdminMonitoringResponse.PaymentView::from).toList();
  }

  @Transactional(readOnly = true)
  public List<AdminMonitoringResponse.VerificationView> verifications(String email) {
    requireAdmin(email);
    return verifications.findAll().stream().map(AdminMonitoringResponse.VerificationView::from).toList();
  }

  private void requireAdmin(String email) {
    User user = users.findByEmailIgnoreCase(email)
        .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
    if (user.getRole() != Role.ADMIN) {
      throw new ApiException(HttpStatus.FORBIDDEN, "Administrator access required");
    }
  }
}

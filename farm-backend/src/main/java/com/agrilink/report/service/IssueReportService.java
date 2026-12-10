package com.agrilink.report.service;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.order.domain.Order;
import com.agrilink.order.repository.OrderRepository;
import com.agrilink.product.domain.Product;
import com.agrilink.product.repository.ProductRepository;
import com.agrilink.report.api.CreateIssueReportRequest;
import com.agrilink.report.api.IssueReportResponse;
import com.agrilink.report.api.ResolveIssueReportRequest;
import com.agrilink.report.domain.IssueReport;
import com.agrilink.report.repository.IssueReportRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
public class IssueReportService {
    private final IssueReportRepository reports;
    private final UserRepository users;
    private final ProductRepository products;
    private final OrderRepository orders;

    public IssueReportService(
            IssueReportRepository reports,
            UserRepository users,
            ProductRepository products,
            OrderRepository orders) {
        this.reports = reports;
        this.users = users;
        this.products = products;
        this.orders = orders;
    }

    @Transactional
    public IssueReportResponse create(String email, CreateIssueReportRequest request) {
        User reporter = user(email);
        Product listing =
                request.listingId() == null
                        ? null
                        : products.findById(request.listingId())
                                .orElseThrow(
                                        () ->
                                                new ApiException(
                                                        HttpStatus.NOT_FOUND, "Listing not found"));
        Order order =
                request.orderId() == null
                        ? null
                        : orders.findById(request.orderId())
                                .orElseThrow(
                                        () ->
                                                new ApiException(
                                                        HttpStatus.NOT_FOUND, "Order not found"));
        if (order != null
                && !order.getBuyer().getEmail().equalsIgnoreCase(email)
                && !order.getFarmer().getEmail().equalsIgnoreCase(email))
            throw new ApiException(HttpStatus.FORBIDDEN, "You cannot report this order");
        return IssueReportResponse.from(
                reports.save(new IssueReport(reporter, listing, order, request.reason())));
    }

    @Transactional(readOnly = true)
    public List<IssueReportResponse> list(String email) {
        requireAdmin(email);
        return reports.findAllByOrderByCreatedAtDesc().stream()
                .map(IssueReportResponse::from)
                .toList();
    }

    @Transactional
    public IssueReportResponse resolve(String email, UUID id, ResolveIssueReportRequest request) {
        User admin = requireAdmin(email);
        IssueReport report =
                reports.findById(id)
                        .orElseThrow(
                                () ->
                                        new ApiException(
                                                HttpStatus.NOT_FOUND, "Issue report not found"));
        report.resolve(admin, request.resolutionNote());
        return IssueReportResponse.from(report);
    }

    private User requireAdmin(String email) {
        User user = user(email);
        if (user.getRole() != Role.ADMIN)
            throw new ApiException(HttpStatus.FORBIDDEN, "Administrator access required");
        return user;
    }

    private User user(String email) {
        return users.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
    }
}

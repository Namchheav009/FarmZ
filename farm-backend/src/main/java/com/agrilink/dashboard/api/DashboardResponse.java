package com.agrilink.dashboard.api;

import java.math.BigDecimal;
import java.util.Map;

public record DashboardResponse(
        long totalUsers,
        long totalFarmers,
        long totalBuyers,
        long activeListings,
        long totalOrders,
        long completedOrders,
        long pendingPayments,
        long verifiedPayments,
        BigDecimal verifiedSales,
        Map<String, Long> orderStatuses) {}

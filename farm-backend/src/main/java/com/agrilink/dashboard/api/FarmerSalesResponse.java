package com.agrilink.dashboard.api;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public record FarmerSalesResponse(
        BigDecimal verifiedSales,
        BigDecimal outstandingPayments,
        long completedOrders,
        List<RecentTransaction> recentTransactions) {
    public record RecentTransaction(
            UUID orderId, String status, BigDecimal amount, String currency) {}
}

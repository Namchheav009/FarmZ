package com.agrilink.report.api;

import com.agrilink.report.domain.IssueReport;

import java.time.Instant;
import java.util.UUID;

public record IssueReportResponse(
        UUID id,
        String reporterEmail,
        UUID listingId,
        UUID orderId,
        String reason,
        String status,
        String resolutionNote,
        Instant createdAt,
        Instant resolvedAt) {
    public static IssueReportResponse from(IssueReport report) {
        return new IssueReportResponse(
                report.getId(),
                report.getReporterEmail(),
                report.getListingId(),
                report.getOrderId(),
                report.getReason(),
                report.getStatus(),
                report.getResolutionNote(),
                report.getCreatedAt(),
                report.getResolvedAt());
    }
}

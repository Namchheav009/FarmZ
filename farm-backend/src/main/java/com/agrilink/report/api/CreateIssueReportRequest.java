package com.agrilink.report.api;

import jakarta.validation.constraints.NotBlank;

import java.util.UUID;

public record CreateIssueReportRequest(@NotBlank String reason, UUID listingId, UUID orderId) {}

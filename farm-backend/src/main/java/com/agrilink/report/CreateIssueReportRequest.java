package com.agrilink.report;

import jakarta.validation.constraints.NotBlank;
import java.util.UUID;

public record CreateIssueReportRequest(@NotBlank String reason, UUID listingId, UUID orderId) {}

package com.agrilink.report.api;

import jakarta.validation.constraints.NotBlank;

public record ResolveIssueReportRequest(@NotBlank String resolutionNote) {}

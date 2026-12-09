package com.agrilink.report;

import jakarta.validation.constraints.NotBlank;

public record ResolveIssueReportRequest(@NotBlank String resolutionNote) {}

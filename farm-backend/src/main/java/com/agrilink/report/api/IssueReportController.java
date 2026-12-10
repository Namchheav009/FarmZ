package com.agrilink.report.api;

import com.agrilink.report.service.IssueReportService;

import jakarta.validation.Valid;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
public class IssueReportController {
    private final IssueReportService service;

    public IssueReportController(IssueReportService service) {
        this.service = service;
    }

    @PostMapping("/reports")
    IssueReportResponse create(
            Authentication auth, @Valid @RequestBody CreateIssueReportRequest request) {
        return service.create(auth.getName(), request);
    }

    @GetMapping("/admin/reports")
    List<IssueReportResponse> list(Authentication auth) {
        return service.list(auth.getName());
    }

    @PatchMapping("/admin/reports/{id}")
    IssueReportResponse resolve(
            Authentication auth,
            @PathVariable UUID id,
            @Valid @RequestBody ResolveIssueReportRequest request) {
        return service.resolve(auth.getName(), id, request);
    }
}

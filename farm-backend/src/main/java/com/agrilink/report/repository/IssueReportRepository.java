package com.agrilink.report.repository;

import com.agrilink.report.domain.IssueReport;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.*;

public interface IssueReportRepository extends JpaRepository<IssueReport, UUID> {
    List<IssueReport> findAllByOrderByCreatedAtDesc();
}

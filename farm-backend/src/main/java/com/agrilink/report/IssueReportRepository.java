package com.agrilink.report;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;

public interface IssueReportRepository extends JpaRepository<IssueReport, UUID> {
  List<IssueReport> findAllByOrderByCreatedAtDesc();
}

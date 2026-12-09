package com.agrilink.catalog;
import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface UnitRepository extends JpaRepository<Unit,UUID> { Optional<Unit> findFirstByActiveTrueOrderByCodeAsc(); }

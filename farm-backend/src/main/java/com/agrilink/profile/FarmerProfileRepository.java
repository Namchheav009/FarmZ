package com.agrilink.profile;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.UUID;

public interface FarmerProfileRepository extends JpaRepository<FarmerProfile, UUID> {}

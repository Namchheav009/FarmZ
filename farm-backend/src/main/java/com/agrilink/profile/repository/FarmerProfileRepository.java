package com.agrilink.profile.repository;

import com.agrilink.profile.domain.FarmerProfile;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface FarmerProfileRepository extends JpaRepository<FarmerProfile, UUID> {}

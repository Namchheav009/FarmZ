package com.agrilink.profile.repository;

import com.agrilink.profile.domain.BuyerProfile;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface BuyerProfileRepository extends JpaRepository<BuyerProfile, UUID> {}

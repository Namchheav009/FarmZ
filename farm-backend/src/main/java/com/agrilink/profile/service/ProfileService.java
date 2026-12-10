package com.agrilink.profile.service;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.profile.api.BuyerProfileRequest;
import com.agrilink.profile.api.BuyerProfileResponse;
import com.agrilink.profile.api.FarmerProfileRequest;
import com.agrilink.profile.api.FarmerProfileResponse;
import com.agrilink.profile.domain.BuyerProfile;
import com.agrilink.profile.domain.FarmerProfile;
import com.agrilink.profile.repository.BuyerProfileRepository;
import com.agrilink.profile.repository.FarmerProfileRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class ProfileService {
    private final UserRepository users;
    private final FarmerProfileRepository farmers;
    private final BuyerProfileRepository buyers;

    public ProfileService(
            UserRepository users, FarmerProfileRepository farmers, BuyerProfileRepository buyers) {
        this.users = users;
        this.farmers = farmers;
        this.buyers = buyers;
    }

    @Transactional
    public FarmerProfileResponse farmer(String email, FarmerProfileRequest request) {
        User user = user(email, Role.FARMER);
        FarmerProfile profile =
                farmers.findById(user.getId())
                        .map(
                                existing -> {
                                    existing.update(request.farmName(), request.location());
                                    return existing;
                                })
                        .orElseGet(
                                () ->
                                        new FarmerProfile(
                                                user, request.farmName(), request.location()));
        return FarmerProfileResponse.from(farmers.save(profile));
    }

    @Transactional(readOnly = true)
    public FarmerProfileResponse getFarmer(UUID userId) {
        return farmers.findById(userId)
                .map(FarmerProfileResponse::from)
                .orElseThrow(
                        () -> new ApiException(HttpStatus.NOT_FOUND, "Farmer profile not found"));
    }

    @Transactional
    public BuyerProfileResponse buyer(String email, BuyerProfileRequest request) {
        User user = user(email, Role.BUYER);
        BuyerProfile profile =
                buyers.findById(user.getId())
                        .map(
                                existing -> {
                                    existing.update(request.buyerName(), request.buyerType());
                                    return existing;
                                })
                        .orElseGet(
                                () ->
                                        new BuyerProfile(
                                                user, request.buyerName(), request.buyerType()));
        return BuyerProfileResponse.from(buyers.save(profile));
    }

    @Transactional(readOnly = true)
    public BuyerProfileResponse getBuyer(UUID userId) {
        return buyers.findById(userId)
                .map(BuyerProfileResponse::from)
                .orElseThrow(
                        () -> new ApiException(HttpStatus.NOT_FOUND, "Buyer profile not found"));
    }

    private User user(String email, Role role) {
        User user =
                users.findByEmailIgnoreCase(email)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "User not found"));
        if (user.getRole() != role)
            throw new ApiException(HttpStatus.FORBIDDEN, "Profile does not match account role");
        return user;
    }
}

package com.agrilink.profile.domain;

import com.agrilink.auth.domain.User;

import jakarta.persistence.*;

import java.util.UUID;

@Entity
@Table(name = "farmer_profiles")
public class FarmerProfile {
    @Id
    @Column(name = "user_id")
    private UUID userId;

    @OneToOne(fetch = FetchType.LAZY)
    @MapsId
    @JoinColumn(name = "user_id")
    private User user;

    @Column(name = "farm_name", nullable = false)
    private String farmName;

    private String location;

    protected FarmerProfile() {}

    public FarmerProfile(User user, String farmName, String location) {
        this.user = user;
        this.farmName = farmName;
        this.location = location;
    }

    public UUID getUserId() {
        return userId;
    }

    public User getUser() {
        return user;
    }

    public String getFarmName() {
        return farmName;
    }

    public String getLocation() {
        return location;
    }

    public void update(String farmName, String location) {
        this.farmName = farmName;
        this.location = location;
    }
}

package com.agrilink.profile.domain;

import com.agrilink.auth.domain.User;

import jakarta.persistence.*;

import java.util.UUID;

@Entity
@Table(name = "buyer_profiles")
public class BuyerProfile {
    @Id
    @Column(name = "user_id")
    private UUID userId;

    @OneToOne(fetch = FetchType.LAZY)
    @MapsId
    @JoinColumn(name = "user_id")
    private User user;

    @Column(name = "buyer_name", nullable = false)
    private String buyerName;

    @Column(name = "buyer_type")
    private String buyerType;

    protected BuyerProfile() {}

    public BuyerProfile(User user, String buyerName, String buyerType) {
        this.user = user;
        this.buyerName = buyerName;
        this.buyerType = buyerType;
    }

    public UUID getUserId() {
        return userId;
    }

    public User getUser() {
        return user;
    }

    public String getBuyerName() {
        return buyerName;
    }

    public String getBuyerType() {
        return buyerType;
    }

    public void update(String buyerName, String buyerType) {
        this.buyerName = buyerName;
        this.buyerType = buyerType;
    }
}

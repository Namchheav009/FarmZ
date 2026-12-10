package com.agrilink.catalog.domain;

import jakarta.persistence.*;

import java.util.UUID;

@Entity
@Table(name = "categories")
public class Category {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "name_en", nullable = false)
    private String nameEn;

    @Column(name = "name_km", nullable = false)
    private String nameKm;

    @Column(nullable = false)
    private boolean active = true;

    protected Category() {}

    public Category(String km, String en) {
        nameKm = km;
        nameEn = en;
    }

    public UUID getId() {
        return id;
    }

    public String getNameKm() {
        return nameKm;
    }

    public String getNameEn() {
        return nameEn;
    }

    public boolean isActive() {
        return active;
    }

    public void update(String km, String en) {
        nameKm = km;
        nameEn = en;
    }

    public void setActive(boolean value) {
        active = value;
    }
}

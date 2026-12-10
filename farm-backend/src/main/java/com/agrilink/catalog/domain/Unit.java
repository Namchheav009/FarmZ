package com.agrilink.catalog.domain;

import jakarta.persistence.*;

import java.util.UUID;

@Entity
@Table(name = "units")
public class Unit {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, unique = true)
    private String code;

    @Column(name = "name_km", nullable = false)
    private String nameKm;

    @Column(nullable = false)
    private boolean active = true;

    protected Unit() {}

    public Unit(String code, String km) {
        this.code = code;
        nameKm = km;
    }

    public UUID getId() {
        return id;
    }

    public String getCode() {
        return code;
    }

    public String getNameKm() {
        return nameKm;
    }

    public boolean isActive() {
        return active;
    }

    public void update(String nextCode, String km) {
        code = nextCode;
        nameKm = km;
    }

    public void setActive(boolean value) {
        active = value;
    }
}

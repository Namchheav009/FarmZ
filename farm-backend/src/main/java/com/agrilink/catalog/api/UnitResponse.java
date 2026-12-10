package com.agrilink.catalog.api;

import com.agrilink.catalog.domain.Unit;

import java.util.UUID;

public record UnitResponse(UUID id, String code, String nameKm, boolean active) {
    public static UnitResponse from(Unit u) {
        return new UnitResponse(u.getId(), u.getCode(), u.getNameKm(), u.isActive());
    }
}

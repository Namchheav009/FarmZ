package com.agrilink.catalog;
import java.util.UUID;
public record UnitResponse(UUID id,String code,String nameKm,boolean active){static UnitResponse from(Unit u){return new UnitResponse(u.getId(),u.getCode(),u.getNameKm(),u.isActive());}}

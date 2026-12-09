package com.agrilink.catalog;
import java.util.UUID;
public record CategoryResponse(UUID id,String nameKm,String nameEn,boolean active){static CategoryResponse from(Category c){return new CategoryResponse(c.getId(),c.getNameKm(),c.getNameEn(),c.isActive());}}

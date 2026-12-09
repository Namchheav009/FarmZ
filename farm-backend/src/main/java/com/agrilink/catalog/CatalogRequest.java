package com.agrilink.catalog;
import jakarta.validation.constraints.NotBlank; import jakarta.validation.constraints.Size;
public record CatalogRequest(@NotBlank @Size(max=160) String nameKm,@NotBlank @Size(max=160) String nameEn,@NotBlank @Size(max=30) String code) {}

package com.agrilink.order;
import jakarta.validation.constraints.Size;
public record CancellationRequest(@Size(max=500) String reason) {}

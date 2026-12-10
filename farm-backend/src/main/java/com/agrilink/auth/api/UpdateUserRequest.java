package com.agrilink.auth.api;

import jakarta.validation.constraints.*;

public record UpdateUserRequest(@Email String email) {}

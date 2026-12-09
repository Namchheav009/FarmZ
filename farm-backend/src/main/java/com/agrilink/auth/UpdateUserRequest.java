package com.agrilink.auth;
import jakarta.validation.constraints.*;
public record UpdateUserRequest(@Email String email) {}

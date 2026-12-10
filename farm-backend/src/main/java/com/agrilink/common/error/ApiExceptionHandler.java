package com.agrilink.common.error;

import jakarta.validation.ConstraintViolationException;

import org.springframework.http.*;
import org.springframework.security.authentication.AccountStatusException;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.Map;

@RestControllerAdvice
public class ApiExceptionHandler {
    @ExceptionHandler(ApiException.class)
    ResponseEntity<?> api(ApiException e) {
        return body(e.status(), e.getMessage());
    }

    @ExceptionHandler({MethodArgumentNotValidException.class, ConstraintViolationException.class})
    ResponseEntity<?> validation(Exception e) {
        return body(HttpStatus.BAD_REQUEST, "Request validation failed");
    }

    @ExceptionHandler({BadCredentialsException.class, AccountStatusException.class})
    ResponseEntity<?> invalidCredentials() {
        return body(HttpStatus.UNAUTHORIZED, "Email or password is incorrect.");
    }

    private ResponseEntity<?> body(HttpStatus s, String m) {
        return ResponseEntity.status(s)
                .body(Map.of("timestamp", Instant.now(), "status", s.value(), "message", m));
    }
}

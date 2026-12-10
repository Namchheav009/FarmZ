package com.agrilink.auth.service;

import com.agrilink.auth.api.AuthResponse;
import com.agrilink.auth.api.LoginRequest;
import com.agrilink.auth.api.RegisterRequest;
import com.agrilink.auth.domain.RefreshToken;
import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.RefreshTokenRepository;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.security.JwtService;

import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.*;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.*;

@Service
public class AuthService {
    private final UserRepository users;
    private final RefreshTokenRepository refreshTokens;
    private final PasswordEncoder encoder;
    private final AuthenticationManager auth;
    private final JwtService jwt;
    private final SecureRandom random = new SecureRandom();

    public AuthService(
            UserRepository users,
            RefreshTokenRepository refreshTokens,
            PasswordEncoder encoder,
            AuthenticationManager auth,
            JwtService jwt) {
        this.users = users;
        this.refreshTokens = refreshTokens;
        this.encoder = encoder;
        this.auth = auth;
        this.jwt = jwt;
    }

    @Transactional
    public AuthResponse register(RegisterRequest r) {
        if (r.role() == Role.ADMIN)
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "Administrator registration is restricted");
        if (users.findByEmailIgnoreCase(r.email()).isPresent())
            throw new ApiException(HttpStatus.CONFLICT, "Email is already registered");
        User u =
                users.save(
                        new User(
                                r.email().trim().toLowerCase(),
                                encoder.encode(r.password()),
                                r.role(),
                                r.fullName(),
                                r.dateOfBirth(),
                                r.sex()));
        return response(u);
    }

    @Transactional
    public AuthResponse login(LoginRequest r) {
        Authentication a =
                auth.authenticate(
                        new UsernamePasswordAuthenticationToken(
                                r.email().trim().toLowerCase(), r.password()));
        return response(users.findByEmailIgnoreCase(a.getName()).orElseThrow());
    }

    @Transactional
    public AuthResponse refresh(String raw) {
        RefreshToken old =
                refreshTokens
                        .findByTokenHash(hash(raw))
                        .filter(RefreshToken::usable)
                        .orElseThrow(
                                () ->
                                        new ApiException(
                                                HttpStatus.UNAUTHORIZED,
                                                "Refresh token is invalid or expired"));
        old.revoke();
        return response(old.getUser());
    }

    @Transactional
    public void logout(String raw) {
        refreshTokens.findByTokenHash(hash(raw)).ifPresent(RefreshToken::revoke);
    }

    private AuthResponse response(User u) {
        UserDetails d =
                org.springframework.security.core.userdetails.User.withUsername(u.getEmail())
                        .password(u.getPasswordHash())
                        .roles(u.getRole().name())
                        .build();
        String raw = newToken();
        refreshTokens.save(new RefreshToken(u, hash(raw), Instant.now().plus(30, ChronoUnit.DAYS)));
        return new AuthResponse(jwt.issue(d), raw, "Bearer", u.getEmail(), u.getRole());
    }

    private String newToken() {
        byte[] b = new byte[48];
        random.nextBytes(b);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(b);
    }

    private String hash(String raw) {
        try {
            return HexFormat.of()
                    .formatHex(
                            MessageDigest.getInstance("SHA-256")
                                    .digest(raw.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }
}

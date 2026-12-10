package com.agrilink.config;

import com.agrilink.security.JwtAuthenticationFilter;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.*;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.*;

import java.util.List;

@Configuration
@EnableMethodSecurity
public class SecurityConfig {
    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    SecurityFilterChain security(
            HttpSecurity http,
            JwtAuthenticationFilter jwt,
            @Value("${FARMZ_ALLOWED_ORIGINS:http://localhost:5173,http://localhost:8081}")
                    List<String> allowedOrigins)
            throws Exception {
        return http.csrf(c -> c.disable())
                .cors(
                        c ->
                                c.configurationSource(
                                        r -> {
                                            CorsConfiguration x = new CorsConfiguration();
                                            x.setAllowedOrigins(
                                                    allowedOrigins.stream()
                                                            .map(String::trim)
                                                            .filter(origin -> !origin.isEmpty())
                                                            .toList());
                                            x.setAllowedMethods(
                                                    List.of(
                                                            "GET", "POST", "PATCH", "PUT", "DELETE",
                                                            "OPTIONS"));
                                            x.setAllowedHeaders(
                                                    List.of("Authorization", "Content-Type"));
                                            return x;
                                        }))
                .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(
                        a ->
                                a.requestMatchers(
                                                "/auth/**",
                                                "/swagger-ui.html",
                                                "/swagger-ui/**",
                                                "/v3/api-docs/**")
                                        .permitAll()
                                        .anyRequest()
                                        .authenticated())
                .addFilterBefore(jwt, UsernamePasswordAuthenticationFilter.class)
                .build();
    }
}

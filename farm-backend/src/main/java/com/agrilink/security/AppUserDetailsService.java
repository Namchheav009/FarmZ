package com.agrilink.security;

import com.agrilink.auth.repository.UserRepository;

import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;

@Service
public class AppUserDetailsService implements UserDetailsService {
    private final UserRepository users;

    public AppUserDetailsService(UserRepository users) {
        this.users = users;
    }

    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        return users.findByEmailIgnoreCase(email)
                .map(
                        u ->
                                User.withUsername(u.getEmail())
                                        .password(u.getPasswordHash())
                                        .roles(u.getRole().name())
                                        .disabled(!u.getStatus().equals("ACTIVE"))
                                        .build())
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
    }
}

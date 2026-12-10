package com.agrilink.auth.domain;

import jakarta.persistence.*;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, unique = true)
    private String email;

    @Column(name = "full_name", length = 120)
    private String fullName;

    @Column(name = "date_of_birth")
    private LocalDate dateOfBirth;

    @Enumerated(EnumType.STRING)
    @Column(length = 16)
    private Sex sex;

    @Column(name = "password_hash", nullable = false)
    private String passwordHash;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Role role;

    @Column(nullable = false)
    private String status = "ACTIVE";

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    protected User() {}

    public User(String email, String passwordHash, Role role, String fullName,
                LocalDate dateOfBirth, Sex sex) {
        this.email = email;
        this.passwordHash = passwordHash;
        this.role = role;
        updatePersonalDetails(fullName, dateOfBirth, sex);
    }

    public String getFullName() { return fullName; }

    public LocalDate getDateOfBirth() { return dateOfBirth; }

    public Sex getSex() { return sex; }

    public void updatePersonalDetails(String fullName, LocalDate dateOfBirth, Sex sex) {
        this.fullName = fullName.strip();
        this.dateOfBirth = dateOfBirth;
        this.sex = sex;
        updatedAt = Instant.now();
    }

    public UUID getId() {
        return id;
    }

    public String getEmail() {
        return email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void changeEmail(String next) {
        email = next.trim().toLowerCase();
        updatedAt = Instant.now();
    }

    public void changePassword(String encoded) {
        this.passwordHash = encoded;
        this.updatedAt = Instant.now();
    }

    public Role getRole() {
        return role;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String next) {
        status = next;
        updatedAt = Instant.now();
    }
}

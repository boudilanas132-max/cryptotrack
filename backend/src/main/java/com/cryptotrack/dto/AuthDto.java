package com.cryptotrack.dto;

import com.cryptotrack.entity.Role;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.Instant;

public class AuthDto {

    public record RegisterRequest(
        @NotBlank(message = "Le nom complet est obligatoire")
        @Size(min = 2, max = 120, message = "Le nom doit contenir entre 2 et 120 caractères")
        String fullName,

        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "Format d'email invalide")
        String email,

        @NotBlank(message = "Le mot de passe est obligatoire")
        @Size(min = 6, max = 100, message = "Le mot de passe doit contenir au moins 6 caractères")
        String password,

        String preferredCurrency
    ) {}

    public record LoginRequest(
        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "Format d'email invalide")
        String email,

        @NotBlank(message = "Le mot de passe est obligatoire")
        String password
    ) {}

    public record UserProfileDto(
        Long id,
        String fullName,
        String email,
        Role role,
        boolean enabled,
        String avatarUrl,
        String preferredCurrency,
        Instant createdAt
    ) {}

    public record AuthResponse(
        String token,
        String tokenType,
        long expiresInMs,
        UserProfileDto user
    ) {}

    public record UpdateProfileRequest(
        @NotBlank(message = "Le nom complet est obligatoire")
        @Size(min = 2, max = 120, message = "Le nom doit contenir entre 2 et 120 caractères")
        String fullName,

        String avatarUrl,

        @Size(min = 3, max = 10)
        String preferredCurrency
    ) {}

    public record ChangePasswordRequest(
        @NotBlank(message = "Le mot de passe actuel est obligatoire")
        String currentPassword,

        @NotBlank(message = "Le nouveau mot de passe est obligatoire")
        @Size(min = 6, max = 100, message = "Le nouveau mot de passe doit contenir au moins 6 caractères")
        String newPassword
    ) {}
}

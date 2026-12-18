package com.cryptotrack.dto;

import com.cryptotrack.entity.Role;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.Instant;

public class AdminDto {

    public record AdminUserResponse(
        Long id,
        String fullName,
        String email,
        Role role,
        boolean enabled,
        String preferredCurrency,
        int portfoliosCount,
        Instant createdAt
    ) {}

    public record UpdateUserStatusRequest(
        @NotNull(message = "Le statut enabled est obligatoire")
        Boolean enabled
    ) {}

    public record UpdateUserRoleRequest(
        @NotNull(message = "Le rôle est obligatoire")
        Role role
    ) {}

    public record AdminStatsResponse(
        long totalUsers,
        long activeUsers,
        long totalPortfolios,
        long totalTransactions,
        BigDecimal totalSimulatedVolume,
        long totalCryptos,
        long activeCryptos
    ) {}
}

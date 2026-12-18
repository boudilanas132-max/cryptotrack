package com.cryptotrack.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

public class PortfolioDto {

    public record CreatePortfolioRequest(
        @NotBlank(message = "Le nom du portefeuille est obligatoire")
        @Size(min = 2, max = 120, message = "Le nom doit contenir entre 2 et 120 caractères")
        String name,

        @Size(max = 500)
        String description,

        @DecimalMin(value = "100.0", message = "Le solde initial doit être d'au moins 100")
        BigDecimal initialBalance
    ) {}

    public record UpdatePortfolioRequest(
        @NotBlank(message = "Le nom du portefeuille est obligatoire")
        @Size(min = 2, max = 120)
        String name,

        @Size(max = 500)
        String description
    ) {}

    public record HoldingResponse(
        Long id,
        Long cryptoId,
        String coingeckoId,
        String symbol,
        String name,
        String imageUrl,
        BigDecimal quantity,
        BigDecimal averageBuyPrice,
        BigDecimal currentPrice,
        BigDecimal currentValue,
        BigDecimal investedValue,
        BigDecimal profitLoss,
        BigDecimal profitLossPercentage,
        BigDecimal allocationPercentage
    ) {}

    public record PortfolioResponse(
        Long id,
        String name,
        String description,
        BigDecimal cashBalance,
        BigDecimal initialBalance,
        BigDecimal holdingsValue,
        BigDecimal totalValue,
        BigDecimal totalProfitLoss,
        BigDecimal totalProfitLossPercentage,
        List<HoldingResponse> holdings,
        Instant createdAt,
        Instant updatedAt
    ) {}

    public record AllocationItemDto(
        String label,
        String symbol,
        BigDecimal value,
        BigDecimal percentage
    ) {}

    public record PortfolioStatsResponse(
        Long portfolioId,
        String portfolioName,
        BigDecimal cashBalance,
        BigDecimal initialBalance,
        BigDecimal holdingsValue,
        BigDecimal totalValue,
        BigDecimal totalProfitLoss,
        BigDecimal totalProfitLossPercentage,
        int totalTransactions,
        int distinctAssetsCount,
        HoldingResponse bestPerformer,
        HoldingResponse worstPerformer,
        List<AllocationItemDto> allocations
    ) {}
}

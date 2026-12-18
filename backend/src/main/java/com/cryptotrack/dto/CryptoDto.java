package com.cryptotrack.dto;

import jakarta.validation.constraints.NotBlank;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

public class CryptoDto {

    public record CryptoResponse(
        Long id,
        String coingeckoId,
        String symbol,
        String name,
        String imageUrl,
        BigDecimal currentPrice,
        BigDecimal priceChangePercentage24h,
        BigDecimal marketCap,
        BigDecimal totalVolume,
        BigDecimal high24h,
        BigDecimal low24h,
        Integer marketCapRank,
        boolean active,
        Instant lastUpdated,
        boolean isFavorite
    ) {}

    public record PricePointDto(
        long timestampMs,
        BigDecimal price
    ) {}

    public record CryptoChartResponse(
        Long cryptoId,
        String coingeckoId,
        String symbol,
        String name,
        int days,
        String source,
        List<PricePointDto> prices
    ) {}

    public record AdminCryptoRequest(
        @NotBlank(message = "L'identifiant CoinGecko est obligatoire")
        String coingeckoId,

        @NotBlank(message = "Le symbole est obligatoire")
        String symbol,

        @NotBlank(message = "Le nom est obligatoire")
        String name,

        String imageUrl,
        BigDecimal currentPrice,
        Integer marketCapRank,
        Boolean active
    ) {}
}

package com.cryptotrack.service;

import com.cryptotrack.dto.CryptoDto.CryptoChartResponse;
import com.cryptotrack.dto.CryptoDto.PricePointDto;
import com.cryptotrack.entity.Cryptocurrency;
import com.cryptotrack.repository.CryptocurrencyRepository;
import com.fasterxml.jackson.databind.JsonNode;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestClient;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

@Service
public class CoinGeckoService {

    private static final Logger log = LoggerFactory.getLogger(CoinGeckoService.class);

    private final RestClient coinGeckoRestClient;
    private final CryptocurrencyRepository cryptocurrencyRepository;
    private final long chartCacheSeconds;

    private final Map<String, CachedChart> chartCache = new ConcurrentHashMap<>();

    private record CachedChart(Instant expiresAt, CryptoChartResponse response) {}

    public CoinGeckoService(
        RestClient coinGeckoRestClient,
        CryptocurrencyRepository cryptocurrencyRepository,
        @Value("${app.coingecko.chart-cache-seconds:300}") long chartCacheSeconds
    ) {
        this.coinGeckoRestClient = coinGeckoRestClient;
        this.cryptocurrencyRepository = cryptocurrencyRepository;
        this.chartCacheSeconds = chartCacheSeconds;
    }

    @Scheduled(fixedDelayString = "${app.coingecko.sync-interval-ms:120000}", initialDelay = 15000)
    public void scheduledPriceSync() {
        syncPricesFromCoinGecko();
    }

    @Transactional
    public int syncPricesFromCoinGecko() {
        List<Cryptocurrency> activeCryptos = cryptocurrencyRepository.findByActiveTrueOrderByMarketCapRankAscIdAsc();
        if (activeCryptos.isEmpty()) {
            return 0;
        }

        String idsParam = activeCryptos.stream()
            .map(Cryptocurrency::getCoingeckoId)
            .collect(Collectors.joining(","));

        try {
            JsonNode markets = coinGeckoRestClient.get()
                .uri(uriBuilder -> uriBuilder
                    .path("/coins/markets")
                    .queryParam("vs_currency", "usd")
                    .queryParam("ids", idsParam)
                    .queryParam("order", "market_cap_desc")
                    .queryParam("sparkline", "false")
                    .queryParam("price_change_percentage", "24h")
                    .build())
                .retrieve()
                .body(JsonNode.class);

            if (markets == null || !markets.isArray()) {
                log.warn("CoinGecko /coins/markets returned unexpected payload");
                return 0;
            }

            Map<String, Cryptocurrency> byGeckoId = activeCryptos.stream()
                .collect(Collectors.toMap(c -> c.getCoingeckoId().toLowerCase(), c -> c, (a, b) -> a));

            int updatedCount = 0;
            Instant now = Instant.now();

            for (JsonNode item : markets) {
                String id = item.path("id").asText("").toLowerCase();
                Cryptocurrency crypto = byGeckoId.get(id);
                if (crypto == null) {
                    continue;
                }

                if (item.hasNonNull("current_price")) {
                    crypto.setCurrentPrice(item.get("current_price").decimalValue());
                }
                if (item.hasNonNull("price_change_percentage_24h")) {
                    crypto.setPriceChangePercentage24h(item.get("price_change_percentage_24h").decimalValue());
                }
                if (item.hasNonNull("market_cap")) {
                    crypto.setMarketCap(item.get("market_cap").decimalValue());
                }
                if (item.hasNonNull("total_volume")) {
                    crypto.setTotalVolume(item.get("total_volume").decimalValue());
                }
                if (item.hasNonNull("high_24h")) {
                    crypto.setHigh24h(item.get("high_24h").decimalValue());
                }
                if (item.hasNonNull("low_24h")) {
                    crypto.setLow24h(item.get("low_24h").decimalValue());
                }
                if (item.hasNonNull("market_cap_rank")) {
                    crypto.setMarketCapRank(item.get("market_cap_rank").asInt());
                }
                String image = item.path("image").asText(null);
                if (image != null && !image.isBlank()) {
                    crypto.setImageUrl(image);
                }
                crypto.setLastUpdated(now);
                cryptocurrencyRepository.save(crypto);
                updatedCount++;
            }

            log.info("CoinGecko sync succeeded: updated {} cryptocurrencies", updatedCount);
            return updatedCount;
        } catch (Exception ex) {
            // Non-functional requirement: gracefully handle CoinGecko unavailability / rate limiting
            log.warn("CoinGecko API unavailable or rate-limited during sync (keeping cached DB prices): {}", ex.getMessage());
            return 0;
        }
    }

    public CryptoChartResponse getMarketChart(Cryptocurrency crypto, int days) {
        int safeDays = switch (days) {
            case 1, 7, 30, 90, 365 -> days;
            default -> 7;
        };
        String cacheKey = crypto.getCoingeckoId() + ":" + safeDays;
        CachedChart cached = chartCache.get(cacheKey);
        if (cached != null && cached.expiresAt().isAfter(Instant.now())) {
            return cached.response();
        }

        try {
            JsonNode chartNode = coinGeckoRestClient.get()
                .uri(uriBuilder -> uriBuilder
                    .path("/coins/{id}/market_chart")
                    .queryParam("vs_currency", "usd")
                    .queryParam("days", safeDays)
                    .build(crypto.getCoingeckoId()))
                .retrieve()
                .body(JsonNode.class);

            if (chartNode != null && chartNode.has("prices") && chartNode.get("prices").isArray()) {
                List<PricePointDto> points = new ArrayList<>();
                for (JsonNode entry : chartNode.get("prices")) {
                    if (entry.isArray() && entry.size() >= 2) {
                        long ts = entry.get(0).asLong();
                        BigDecimal price = entry.get(1).decimalValue();
                        points.add(new PricePointDto(ts, price));
                    }
                }
                if (!points.isEmpty()) {
                    CryptoChartResponse response = new CryptoChartResponse(
                        crypto.getId(),
                        crypto.getCoingeckoId(),
                        crypto.getSymbol(),
                        crypto.getName(),
                        safeDays,
                        "coingecko",
                        points
                    );
                    chartCache.put(cacheKey, new CachedChart(Instant.now().plusSeconds(chartCacheSeconds), response));
                    return response;
                }
            }
        } catch (Exception ex) {
            log.warn("CoinGecko chart unavailable for {} ({}d): {}", crypto.getCoingeckoId(), safeDays, ex.getMessage());
        }

        // Fallback series derived deterministically from currentPrice & 24h change so UI stays responsive
        List<PricePointDto> fallbackPoints = generateFallbackSeries(crypto, safeDays);
        return new CryptoChartResponse(
            crypto.getId(),
            crypto.getCoingeckoId(),
            crypto.getSymbol(),
            crypto.getName(),
            safeDays,
            "cached_fallback",
            fallbackPoints
        );
    }

    private List<PricePointDto> generateFallbackSeries(Cryptocurrency crypto, int days) {
        int pointCount = 24;
        long nowMs = System.currentTimeMillis();
        long stepMs = (days * 24L * 3600L * 1000L) / pointCount;
        BigDecimal current = crypto.getCurrentPrice() != null && crypto.getCurrentPrice().compareTo(BigDecimal.ZERO) > 0
            ? crypto.getCurrentPrice()
            : BigDecimal.ONE;
        double changePct = crypto.getPriceChangePercentage24h() != null
            ? crypto.getPriceChangePercentage24h().doubleValue() / 100.0
            : 0.0;
        double startPrice = current.doubleValue() / Math.max(0.2, 1.0 + changePct);

        List<PricePointDto> points = new ArrayList<>(pointCount);
        for (int i = 0; i < pointCount; i++) {
            double progress = (double) i / (pointCount - 1);
            double wave = Math.sin(i * 0.65) * 0.015 * current.doubleValue();
            double interpolated = startPrice + (current.doubleValue() - startPrice) * progress + (i == pointCount - 1 ? 0 : wave);
            BigDecimal value = BigDecimal.valueOf(Math.max(0.000001, interpolated)).setScale(6, RoundingMode.HALF_UP);
            long ts = nowMs - (long) (pointCount - 1 - i) * stepMs;
            points.add(new PricePointDto(ts, value));
        }
        return points;
    }
}

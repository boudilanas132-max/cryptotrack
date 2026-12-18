package com.cryptotrack.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "cryptocurrencies")
public class Cryptocurrency {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "coingecko_id", nullable = false, unique = true, length = 100)
    private String coingeckoId;

    @Column(nullable = false, length = 20)
    private String symbol;

    @Column(nullable = false, length = 120)
    private String name;

    @Column(name = "image_url", length = 500)
    private String imageUrl;

    @Column(name = "current_price", nullable = false, precision = 24, scale = 8)
    private BigDecimal currentPrice = BigDecimal.ZERO;

    @Column(name = "price_change_percentage_24h", precision = 10, scale = 4)
    private BigDecimal priceChangePercentage24h = BigDecimal.ZERO;

    @Column(name = "market_cap", precision = 28, scale = 2)
    private BigDecimal marketCap = BigDecimal.ZERO;

    @Column(name = "total_volume", precision = 28, scale = 2)
    private BigDecimal totalVolume = BigDecimal.ZERO;

    @Column(name = "high_24h", precision = 24, scale = 8)
    private BigDecimal high24h = BigDecimal.ZERO;

    @Column(name = "low_24h", precision = 24, scale = 8)
    private BigDecimal low24h = BigDecimal.ZERO;

    @Column(name = "market_cap_rank")
    private Integer marketCapRank;

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "last_updated")
    private Instant lastUpdated;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getCoingeckoId() { return coingeckoId; }
    public void setCoingeckoId(String coingeckoId) { this.coingeckoId = coingeckoId; }

    public String getSymbol() { return symbol; }
    public void setSymbol(String symbol) { this.symbol = symbol; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public BigDecimal getCurrentPrice() { return currentPrice; }
    public void setCurrentPrice(BigDecimal currentPrice) { this.currentPrice = currentPrice; }

    public BigDecimal getPriceChangePercentage24h() { return priceChangePercentage24h; }
    public void setPriceChangePercentage24h(BigDecimal priceChangePercentage24h) { this.priceChangePercentage24h = priceChangePercentage24h; }

    public BigDecimal getMarketCap() { return marketCap; }
    public void setMarketCap(BigDecimal marketCap) { this.marketCap = marketCap; }

    public BigDecimal getTotalVolume() { return totalVolume; }
    public void setTotalVolume(BigDecimal totalVolume) { this.totalVolume = totalVolume; }

    public BigDecimal getHigh24h() { return high24h; }
    public void setHigh24h(BigDecimal high24h) { this.high24h = high24h; }

    public BigDecimal getLow24h() { return low24h; }
    public void setLow24h(BigDecimal low24h) { this.low24h = low24h; }

    public Integer getMarketCapRank() { return marketCapRank; }
    public void setMarketCapRank(Integer marketCapRank) { this.marketCapRank = marketCapRank; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public Instant getLastUpdated() { return lastUpdated; }
    public void setLastUpdated(Instant lastUpdated) { this.lastUpdated = lastUpdated; }
}

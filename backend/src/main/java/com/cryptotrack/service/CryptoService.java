package com.cryptotrack.service;

import com.cryptotrack.dto.CryptoDto.CryptoChartResponse;
import com.cryptotrack.dto.CryptoDto.CryptoResponse;
import com.cryptotrack.entity.Cryptocurrency;
import com.cryptotrack.entity.User;
import com.cryptotrack.exception.ResourceNotFoundException;
import com.cryptotrack.repository.CryptocurrencyRepository;
import com.cryptotrack.repository.FavoriteRepository;
import org.springframework.stereotype.Service;

import java.util.Collections;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class CryptoService {

    private final CryptocurrencyRepository cryptocurrencyRepository;
    private final FavoriteRepository favoriteRepository;
    private final CoinGeckoService coinGeckoService;
    private final UserService userService;

    public CryptoService(
        CryptocurrencyRepository cryptocurrencyRepository,
        FavoriteRepository favoriteRepository,
        CoinGeckoService coinGeckoService,
        UserService userService
    ) {
        this.cryptocurrencyRepository = cryptocurrencyRepository;
        this.favoriteRepository = favoriteRepository;
        this.coinGeckoService = coinGeckoService;
        this.userService = userService;
    }

    public List<CryptoResponse> listActiveCryptos(String search) {
        List<Cryptocurrency> cryptos = cryptocurrencyRepository.findByActiveTrueOrderByMarketCapRankAscIdAsc();
        Set<Long> favoriteCryptoIds = getCurrentUserFavoriteIds();

        String query = search != null ? search.trim().toLowerCase() : "";
        return cryptos.stream()
            .filter(c -> query.isEmpty()
                || c.getName().toLowerCase().contains(query)
                || c.getSymbol().toLowerCase().contains(query)
                || c.getCoingeckoId().toLowerCase().contains(query))
            .map(c -> toDto(c, favoriteCryptoIds.contains(c.getId())))
            .toList();
    }

    public CryptoResponse getCryptoById(Long id) {
        Cryptocurrency crypto = cryptocurrencyRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Cryptomonnaie introuvable (id=" + id + ")"));
        boolean isFav = getCurrentUserFavoriteIds().contains(crypto.getId());
        return toDto(crypto, isFav);
    }

    public CryptoChartResponse getCryptoChart(Long id, int days) {
        Cryptocurrency crypto = cryptocurrencyRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Cryptomonnaie introuvable (id=" + id + ")"));
        return coinGeckoService.getMarketChart(crypto, days);
    }

    public int refreshMarketPrices() {
        return coinGeckoService.syncPricesFromCoinGecko();
    }

    public CryptoResponse toDto(Cryptocurrency c, boolean isFavorite) {
        return new CryptoResponse(
            c.getId(),
            c.getCoingeckoId(),
            c.getSymbol(),
            c.getName(),
            c.getImageUrl(),
            c.getCurrentPrice(),
            c.getPriceChangePercentage24h(),
            c.getMarketCap(),
            c.getTotalVolume(),
            c.getHigh24h(),
            c.getLow24h(),
            c.getMarketCapRank(),
            c.isActive(),
            c.getLastUpdated(),
            isFavorite
        );
    }

    private Set<Long> getCurrentUserFavoriteIds() {
        User user = userService.getCurrentUserOrNull();
        if (user == null) {
            return Collections.emptySet();
        }
        return favoriteRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
            .stream()
            .map(f -> f.getCryptocurrency().getId())
            .collect(Collectors.toSet());
    }
}

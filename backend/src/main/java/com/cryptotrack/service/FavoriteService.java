package com.cryptotrack.service;

import com.cryptotrack.dto.CryptoDto.CryptoResponse;
import com.cryptotrack.entity.Cryptocurrency;
import com.cryptotrack.entity.Favorite;
import com.cryptotrack.entity.User;
import com.cryptotrack.exception.ResourceNotFoundException;
import com.cryptotrack.repository.CryptocurrencyRepository;
import com.cryptotrack.repository.FavoriteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class FavoriteService {

    private final FavoriteRepository favoriteRepository;
    private final CryptocurrencyRepository cryptocurrencyRepository;
    private final UserService userService;
    private final CryptoService cryptoService;

    public FavoriteService(
        FavoriteRepository favoriteRepository,
        CryptocurrencyRepository cryptocurrencyRepository,
        UserService userService,
        CryptoService cryptoService
    ) {
        this.favoriteRepository = favoriteRepository;
        this.cryptocurrencyRepository = cryptocurrencyRepository;
        this.userService = userService;
        this.cryptoService = cryptoService;
    }

    @Transactional(readOnly = true)
    public List<CryptoResponse> listFavorites() {
        User user = userService.getCurrentUser();
        return favoriteRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
            .stream()
            .map(fav -> cryptoService.toDto(fav.getCryptocurrency(), true))
            .toList();
    }

    @Transactional
    public CryptoResponse addFavorite(Long cryptoId) {
        User user = userService.getCurrentUser();
        Cryptocurrency crypto = cryptocurrencyRepository.findById(cryptoId)
            .orElseThrow(() -> new ResourceNotFoundException("Cryptomonnaie introuvable"));

        if (!favoriteRepository.existsByUserIdAndCryptocurrencyId(user.getId(), cryptoId)) {
            Favorite fav = new Favorite();
            fav.setUser(user);
            fav.setCryptocurrency(crypto);
            favoriteRepository.save(fav);
        }
        return cryptoService.toDto(crypto, true);
    }

    @Transactional
    public void removeFavorite(Long cryptoId) {
        User user = userService.getCurrentUser();
        favoriteRepository.deleteByUserIdAndCryptocurrencyId(user.getId(), cryptoId);
    }
}

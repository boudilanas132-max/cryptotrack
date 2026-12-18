package com.cryptotrack.service;

import com.cryptotrack.dto.AdminDto.*;
import com.cryptotrack.dto.CryptoDto.AdminCryptoRequest;
import com.cryptotrack.dto.CryptoDto.CryptoResponse;
import com.cryptotrack.entity.Cryptocurrency;
import com.cryptotrack.entity.User;
import com.cryptotrack.exception.BadRequestException;
import com.cryptotrack.exception.ConflictException;
import com.cryptotrack.exception.ResourceNotFoundException;
import com.cryptotrack.repository.CryptocurrencyRepository;
import com.cryptotrack.repository.PortfolioRepository;
import com.cryptotrack.repository.TransactionRepository;
import com.cryptotrack.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

@Service
public class AdminService {

    private final UserRepository userRepository;
    private final CryptocurrencyRepository cryptocurrencyRepository;
    private final PortfolioRepository portfolioRepository;
    private final TransactionRepository transactionRepository;
    private final CryptoService cryptoService;
    private final CoinGeckoService coinGeckoService;
    private final UserService userService;

    public AdminService(
        UserRepository userRepository,
        CryptocurrencyRepository cryptocurrencyRepository,
        PortfolioRepository portfolioRepository,
        TransactionRepository transactionRepository,
        CryptoService cryptoService,
        CoinGeckoService coinGeckoService,
        UserService userService
    ) {
        this.userRepository = userRepository;
        this.cryptocurrencyRepository = cryptocurrencyRepository;
        this.portfolioRepository = portfolioRepository;
        this.transactionRepository = transactionRepository;
        this.cryptoService = cryptoService;
        this.coinGeckoService = coinGeckoService;
        this.userService = userService;
    }

    @Transactional(readOnly = true)
    public List<AdminUserResponse> listAllUsers() {
        return userRepository.findAll().stream()
            .map(u -> new AdminUserResponse(
                u.getId(),
                u.getFullName(),
                u.getEmail(),
                u.getRole(),
                u.isEnabled(),
                u.getPreferredCurrency(),
                portfolioRepository.findByUserIdOrderByCreatedAtAsc(u.getId()).size(),
                u.getCreatedAt()
            ))
            .toList();
    }

    @Transactional
    public AdminUserResponse updateUserStatus(Long userId, UpdateUserStatusRequest request) {
        User currentAdmin = userService.getCurrentUser();
        if (currentAdmin.getId().equals(userId) && !request.enabled()) {
            throw new BadRequestException("Vous ne pouvez pas désactiver votre propre compte administrateur");
        }
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("Utilisateur introuvable"));
        user.setEnabled(request.enabled());
        user = userRepository.save(user);
        return new AdminUserResponse(
            user.getId(),
            user.getFullName(),
            user.getEmail(),
            user.getRole(),
            user.isEnabled(),
            user.getPreferredCurrency(),
            portfolioRepository.findByUserIdOrderByCreatedAtAsc(user.getId()).size(),
            user.getCreatedAt()
        );
    }

    @Transactional
    public AdminUserResponse updateUserRole(Long userId, UpdateUserRoleRequest request) {
        User currentAdmin = userService.getCurrentUser();
        if (currentAdmin.getId().equals(userId)) {
            throw new BadRequestException("Vous ne pouvez pas modifier votre propre rôle");
        }
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("Utilisateur introuvable"));
        user.setRole(request.role());
        user = userRepository.save(user);
        return new AdminUserResponse(
            user.getId(),
            user.getFullName(),
            user.getEmail(),
            user.getRole(),
            user.isEnabled(),
            user.getPreferredCurrency(),
            portfolioRepository.findByUserIdOrderByCreatedAtAsc(user.getId()).size(),
            user.getCreatedAt()
        );
    }

    public List<CryptoResponse> listAllCryptos() {
        return cryptocurrencyRepository.findAllByOrderByMarketCapRankAscIdAsc()
            .stream()
            .map(c -> cryptoService.toDto(c, false))
            .toList();
    }

    @Transactional
    public CryptoResponse createCrypto(AdminCryptoRequest request) {
        String geckoId = request.coingeckoId().trim().toLowerCase();
        if (cryptocurrencyRepository.existsByCoingeckoIdIgnoreCase(geckoId)) {
            throw new ConflictException("Cette cryptomonnaie existe déjà dans le catalogue");
        }

        Cryptocurrency crypto = new Cryptocurrency();
        crypto.setCoingeckoId(geckoId);
        crypto.setSymbol(request.symbol().trim().toUpperCase());
        crypto.setName(request.name().trim());
        crypto.setImageUrl(request.imageUrl());
        crypto.setCurrentPrice(request.currentPrice() != null ? request.currentPrice() : BigDecimal.ZERO);
        crypto.setMarketCapRank(request.marketCapRank());
        crypto.setActive(request.active() != null ? request.active() : true);
        crypto.setLastUpdated(Instant.now());

        crypto = cryptocurrencyRepository.save(crypto);
        coinGeckoService.syncPricesFromCoinGecko();
        return cryptoService.toDto(cryptocurrencyRepository.findById(crypto.getId()).orElse(crypto), false);
    }

    @Transactional
    public CryptoResponse updateCrypto(Long id, AdminCryptoRequest request) {
        Cryptocurrency crypto = cryptocurrencyRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Cryptomonnaie introuvable"));

        crypto.setCoingeckoId(request.coingeckoId().trim().toLowerCase());
        crypto.setSymbol(request.symbol().trim().toUpperCase());
        crypto.setName(request.name().trim());
        if (request.imageUrl() != null) {
            crypto.setImageUrl(request.imageUrl());
        }
        if (request.currentPrice() != null) {
            crypto.setCurrentPrice(request.currentPrice());
        }
        if (request.marketCapRank() != null) {
            crypto.setMarketCapRank(request.marketCapRank());
        }
        if (request.active() != null) {
            crypto.setActive(request.active());
        }
        crypto.setLastUpdated(Instant.now());
        return cryptoService.toDto(cryptocurrencyRepository.save(crypto), false);
    }

    @Transactional
    public void deleteCrypto(Long id) {
        if (!cryptocurrencyRepository.existsById(id)) {
            throw new ResourceNotFoundException("Cryptomonnaie introuvable");
        }
        cryptocurrencyRepository.deleteById(id);
    }

    public int syncMarketNow() {
        return coinGeckoService.syncPricesFromCoinGecko();
    }

    public AdminStatsResponse getApplicationStats() {
        return new AdminStatsResponse(
            userRepository.count(),
            userRepository.countByEnabledTrue(),
            portfolioRepository.count(),
            transactionRepository.count(),
            transactionRepository.sumTotalSimulatedVolume(),
            cryptocurrencyRepository.count(),
            cryptocurrencyRepository.countByActiveTrue()
        );
    }
}

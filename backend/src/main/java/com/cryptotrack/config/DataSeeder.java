package com.cryptotrack.config;

import com.cryptotrack.entity.*;
import com.cryptotrack.repository.*;
import com.cryptotrack.service.CoinGeckoService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

@Configuration
public class DataSeeder {

    private static final Logger log = LoggerFactory.getLogger(DataSeeder.class);

    @Bean
    CommandLineRunner seedDatabase(
        UserRepository userRepository,
        CryptocurrencyRepository cryptoRepository,
        PortfolioRepository portfolioRepository,
        PasswordEncoder passwordEncoder,
        CoinGeckoService coinGeckoService
    ) {
        return args -> {
            seedUsers(userRepository, portfolioRepository, passwordEncoder);
            seedCryptocurrencies(cryptoRepository);
            // Attempt an initial CoinGecko sync without failing startup if offline
            try {
                coinGeckoService.syncPricesFromCoinGecko();
            } catch (Exception ex) {
                log.warn("Initial CoinGecko sync skipped: {}", ex.getMessage());
            }
        };
    }

    private void seedUsers(UserRepository userRepository, PortfolioRepository portfolioRepository, PasswordEncoder passwordEncoder) {
        if (!userRepository.existsByEmailIgnoreCase("admin@cryptotrack.com")) {
            User admin = new User();
            admin.setFullName("Administrateur CryptoTrack");
            admin.setEmail("admin@cryptotrack.com");
            admin.setPasswordHash(passwordEncoder.encode("Admin123!"));
            admin.setRole(Role.ADMIN);
            admin.setEnabled(true);
            admin.setPreferredCurrency("USD");
            admin = userRepository.save(admin);

            Portfolio adminPortfolio = new Portfolio();
            adminPortfolio.setUser(admin);
            adminPortfolio.setName("Portefeuille Admin");
            adminPortfolio.setDescription("Portefeuille de démonstration administrateur");
            adminPortfolio.setInitialBalance(new BigDecimal("25000.0000"));
            adminPortfolio.setCashBalance(new BigDecimal("25000.0000"));
            portfolioRepository.save(adminPortfolio);
            log.info("Seeded admin account: admin@cryptotrack.com / Admin123!");
        }

        if (!userRepository.existsByEmailIgnoreCase("user@cryptotrack.com")) {
            User demoUser = new User();
            demoUser.setFullName("Boudil Anas");
            demoUser.setEmail("user@cryptotrack.com");
            demoUser.setPasswordHash(passwordEncoder.encode("User123!"));
            demoUser.setRole(Role.USER);
            demoUser.setEnabled(true);
            demoUser.setPreferredCurrency("USD");
            demoUser = userRepository.save(demoUser);

            Portfolio userPortfolio = new Portfolio();
            userPortfolio.setUser(demoUser);
            userPortfolio.setName("Portefeuille Principal");
            userPortfolio.setDescription("Portefeuille virtuel principal de simulation");
            userPortfolio.setInitialBalance(new BigDecimal("10000.0000"));
            userPortfolio.setCashBalance(new BigDecimal("10000.0000"));
            portfolioRepository.save(userPortfolio);
            log.info("Seeded demo user account: user@cryptotrack.com / User123!");
        }
    }

    private void seedCryptocurrencies(CryptocurrencyRepository cryptoRepository) {
        if (cryptoRepository.count() > 0) {
            return;
        }
        Instant now = Instant.now();
        List<Cryptocurrency> defaults = List.of(
            buildCrypto("bitcoin", "BTC", "Bitcoin", "https://coin-images.coingecko.com/coins/images/1/large/bitcoin.png", "92450.00", "2.45", "1830000000000", "41200000000", 1, now),
            buildCrypto("ethereum", "ETH", "Ethereum", "https://coin-images.coingecko.com/coins/images/279/large/ethereum.png", "3180.50", "1.82", "382000000000", "18900000000", 2, now),
            buildCrypto("tether", "USDT", "Tether", "https://coin-images.coingecko.com/coins/images/325/large/Tether.png", "1.00", "0.01", "138000000000", "52000000000", 3, now),
            buildCrypto("binancecoin", "BNB", "BNB", "https://coin-images.coingecko.com/coins/images/825/large/bnb-icon2_2x.png", "642.10", "-0.85", "93400000000", "1850000000", 4, now),
            buildCrypto("solana", "SOL", "Solana", "https://coin-images.coingecko.com/coins/images/4128/large/solana.png", "188.40", "4.12", "90500000000", "4200000000", 5, now),
            buildCrypto("ripple", "XRP", "XRP", "https://coin-images.coingecko.com/coins/images/44/large/xrp-symbol-white-128.png", "2.18", "3.05", "124000000000", "5100000000", 6, now),
            buildCrypto("cardano", "ADA", "Cardano", "https://coin-images.coingecko.com/coins/images/975/large/cardano.png", "0.94", "-1.42", "33200000000", "1120000000", 7, now),
            buildCrypto("dogecoin", "DOGE", "Dogecoin", "https://coin-images.coingecko.com/coins/images/5/large/dogecoin.png", "0.31", "5.30", "45600000000", "2700000000", 8, now),
            buildCrypto("avalanche-2", "AVAX", "Avalanche", "https://coin-images.coingecko.com/coins/images/12559/large/Avalanche_Circle_RedWhite_Trans.png", "36.80", "2.15", "15100000000", "680000000", 9, now),
            buildCrypto("polkadot", "DOT", "Polkadot", "https://coin-images.coingecko.com/coins/images/12171/large/polkadot.png", "7.45", "-0.60", "11200000000", "310000000", 10, now),
            buildCrypto("chainlink", "LINK", "Chainlink", "https://coin-images.coingecko.com/coins/images/877/large/chainlink-new-logo.png", "19.85", "3.75", "12400000000", "740000000", 11, now),
            buildCrypto("litecoin", "LTC", "Litecoin", "https://coin-images.coingecko.com/coins/images/2/large/litecoin.png", "104.20", "1.10", "7800000000", "590000000", 12, now)
        );
        cryptoRepository.saveAll(defaults);
        log.info("Seeded {} baseline cryptocurrencies", defaults.size());
    }

    private Cryptocurrency buildCrypto(
        String geckoId, String symbol, String name, String imageUrl,
        String price, String change24h, String marketCap, String volume,
        int rank, Instant now
    ) {
        Cryptocurrency c = new Cryptocurrency();
        c.setCoingeckoId(geckoId);
        c.setSymbol(symbol);
        c.setName(name);
        c.setImageUrl(imageUrl);
        BigDecimal p = new BigDecimal(price);
        c.setCurrentPrice(p);
        c.setPriceChangePercentage24h(new BigDecimal(change24h));
        c.setMarketCap(new BigDecimal(marketCap));
        c.setTotalVolume(new BigDecimal(volume));
        c.setHigh24h(p.multiply(new BigDecimal("1.03")));
        c.setLow24h(p.multiply(new BigDecimal("0.97")));
        c.setMarketCapRank(rank);
        c.setActive(true);
        c.setLastUpdated(now);
        return c;
    }
}

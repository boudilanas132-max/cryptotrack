package com.cryptotrack.repository;

import com.cryptotrack.entity.Cryptocurrency;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CryptocurrencyRepository extends JpaRepository<Cryptocurrency, Long> {
    Optional<Cryptocurrency> findByCoingeckoIdIgnoreCase(String coingeckoId);
    boolean existsByCoingeckoIdIgnoreCase(String coingeckoId);
    List<Cryptocurrency> findByActiveTrueOrderByMarketCapRankAscIdAsc();
    List<Cryptocurrency> findAllByOrderByMarketCapRankAscIdAsc();
    long countByActiveTrue();
}

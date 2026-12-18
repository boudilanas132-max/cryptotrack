package com.cryptotrack.repository;

import com.cryptotrack.entity.Favorite;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface FavoriteRepository extends JpaRepository<Favorite, Long> {
    List<Favorite> findByUserIdOrderByCreatedAtDesc(Long userId);
    Optional<Favorite> findByUserIdAndCryptocurrencyId(Long userId, Long cryptocurrencyId);
    boolean existsByUserIdAndCryptocurrencyId(Long userId, Long cryptocurrencyId);
    void deleteByUserIdAndCryptocurrencyId(Long userId, Long cryptocurrencyId);
}

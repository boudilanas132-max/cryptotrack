package com.cryptotrack.repository;

import com.cryptotrack.entity.PortfolioHolding;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PortfolioHoldingRepository extends JpaRepository<PortfolioHolding, Long> {
    List<PortfolioHolding> findByPortfolioId(Long portfolioId);
    Optional<PortfolioHolding> findByPortfolioIdAndCryptocurrencyId(Long portfolioId, Long cryptocurrencyId);
    void deleteByPortfolioId(Long portfolioId);
}

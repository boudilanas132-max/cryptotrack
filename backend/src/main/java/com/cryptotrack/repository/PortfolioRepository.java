package com.cryptotrack.repository;

import com.cryptotrack.entity.Portfolio;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PortfolioRepository extends JpaRepository<Portfolio, Long> {
    List<Portfolio> findByUserIdOrderByCreatedAtAsc(Long userId);
    Optional<Portfolio> findByIdAndUserId(Long id, Long userId);
}

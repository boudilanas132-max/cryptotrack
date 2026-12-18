package com.cryptotrack.repository;

import com.cryptotrack.entity.Transaction;
import com.cryptotrack.entity.TransactionType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.math.BigDecimal;
import java.util.List;

public interface TransactionRepository extends JpaRepository<Transaction, Long> {
    List<Transaction> findByPortfolioIdOrderByExecutedAtDesc(Long portfolioId);
    List<Transaction> findByPortfolioIdAndTypeOrderByExecutedAtDesc(Long portfolioId, TransactionType type);
    List<Transaction> findByPortfolioUserIdOrderByExecutedAtDesc(Long userId);
    List<Transaction> findByPortfolioUserIdAndTypeOrderByExecutedAtDesc(Long userId, TransactionType type);
    void deleteByPortfolioId(Long portfolioId);

    @Query("SELECT COALESCE(SUM(t.totalAmount), 0) FROM Transaction t")
    BigDecimal sumTotalSimulatedVolume();
}

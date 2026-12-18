package com.cryptotrack.dto;

import com.cryptotrack.entity.TransactionType;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.Instant;

public class TransactionDto {

    public record TradeRequest(
        @NotNull(message = "L'identifiant de la cryptomonnaie est obligatoire")
        Long cryptoId,

        @NotNull(message = "Le type d'opération (BUY/SELL) est obligatoire")
        TransactionType type,

        @NotNull(message = "La quantité est obligatoire")
        @DecimalMin(value = "0.00000001", message = "La quantité doit être strictement positive")
        BigDecimal quantity,

        String note
    ) {}

    public record TransactionResponse(
        Long id,
        Long portfolioId,
        String portfolioName,
        Long cryptoId,
        String cryptoSymbol,
        String cryptoName,
        String cryptoImageUrl,
        TransactionType type,
        BigDecimal quantity,
        BigDecimal unitPrice,
        BigDecimal totalAmount,
        Instant executedAt,
        String note
    ) {}
}

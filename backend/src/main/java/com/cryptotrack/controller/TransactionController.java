package com.cryptotrack.controller;

import com.cryptotrack.dto.TransactionDto.TransactionResponse;
import com.cryptotrack.entity.TransactionType;
import com.cryptotrack.service.PortfolioService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/transactions")
@Tag(name = "Historique des transactions", description = "Historique global des opérations simulées de l'utilisateur (BF11)")
public class TransactionController {

    private final PortfolioService portfolioService;

    public TransactionController(PortfolioService portfolioService) {
        this.portfolioService = portfolioService;
    }

    @GetMapping
    @Operation(summary = "Consulter toutes les transactions de l'utilisateur connecté (BF11)")
    public ResponseEntity<List<TransactionResponse>> listAllMyTransactions(
        @RequestParam(required = false) TransactionType type
    ) {
        return ResponseEntity.ok(portfolioService.getAllMyTransactions(type));
    }
}

package com.cryptotrack.controller;

import com.cryptotrack.dto.PortfolioDto.*;
import com.cryptotrack.dto.TransactionDto.*;
import com.cryptotrack.entity.TransactionType;
import com.cryptotrack.service.PortfolioService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/portfolios")
@Tag(name = "Portefeuille virtuel", description = "Gestion du portefeuille, simulation d'achat/vente et statistiques (BF08-BF12)")
public class PortfolioController {

    private final PortfolioService portfolioService;

    public PortfolioController(PortfolioService portfolioService) {
        this.portfolioService = portfolioService;
    }

    @GetMapping
    @Operation(summary = "Lister les portefeuilles virtuels de l'utilisateur (BF08)")
    public ResponseEntity<List<PortfolioResponse>> listMyPortfolios() {
        return ResponseEntity.ok(portfolioService.listMyPortfolios());
    }

    @GetMapping("/{id}")
    @Operation(summary = "Consulter le détail d'un portefeuille virtuel (BF08)")
    public ResponseEntity<PortfolioResponse> getPortfolio(@PathVariable Long id) {
        return ResponseEntity.ok(portfolioService.getPortfolio(id));
    }

    @PostMapping
    @Operation(summary = "Créer un nouveau portefeuille virtuel (BF08)")
    public ResponseEntity<PortfolioResponse> createPortfolio(@Valid @RequestBody CreatePortfolioRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(portfolioService.createPortfolio(request));
    }

    @PutMapping("/{id}")
    @Operation(summary = "Modifier un portefeuille virtuel (BF08)")
    public ResponseEntity<PortfolioResponse> updatePortfolio(
        @PathVariable Long id,
        @Valid @RequestBody UpdatePortfolioRequest request
    ) {
        return ResponseEntity.ok(portfolioService.updatePortfolio(id, request));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Supprimer un portefeuille virtuel (BF08)")
    public ResponseEntity<Void> deletePortfolio(@PathVariable Long id) {
        portfolioService.deletePortfolio(id);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/reset")
    @Operation(summary = "Réinitialiser un portefeuille virtuel à son solde initial (BF08)")
    public ResponseEntity<PortfolioResponse> resetPortfolio(@PathVariable Long id) {
        return ResponseEntity.ok(portfolioService.resetPortfolio(id));
    }

    @PostMapping("/{id}/transactions")
    @Operation(summary = "Simuler un achat (BUY) ou une vente (SELL) de cryptomonnaie (BF09, BF10)")
    public ResponseEntity<TransactionResponse> executeTrade(
        @PathVariable Long id,
        @Valid @RequestBody TradeRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(portfolioService.executeTrade(id, request));
    }

    @GetMapping("/{id}/transactions")
    @Operation(summary = "Consulter l'historique des transactions d'un portefeuille (BF11)")
    public ResponseEntity<List<TransactionResponse>> getPortfolioTransactions(
        @PathVariable Long id,
        @RequestParam(required = false) TransactionType type
    ) {
        return ResponseEntity.ok(portfolioService.getPortfolioTransactions(id, type));
    }

    @GetMapping("/{id}/stats")
    @Operation(summary = "Afficher la valeur et les performances du portefeuille (BF12)")
    public ResponseEntity<PortfolioStatsResponse> getPortfolioStats(@PathVariable Long id) {
        return ResponseEntity.ok(portfolioService.getPortfolioStats(id));
    }
}

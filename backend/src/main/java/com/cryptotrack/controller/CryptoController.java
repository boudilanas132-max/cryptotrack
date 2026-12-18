package com.cryptotrack.controller;

import com.cryptotrack.dto.CryptoDto.CryptoChartResponse;
import com.cryptotrack.dto.CryptoDto.CryptoResponse;
import com.cryptotrack.service.CryptoService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/cryptos")
@Tag(name = "Cryptomonnaies", description = "Catalogue du marché, prix en temps réel CoinGecko et graphiques (BF04, BF05, BF06)")
public class CryptoController {

    private final CryptoService cryptoService;

    public CryptoController(CryptoService cryptoService) {
        this.cryptoService = cryptoService;
    }

    @GetMapping
    @Operation(summary = "Lister les cryptomonnaies actives (BF04)")
    public ResponseEntity<List<CryptoResponse>> listCryptos(
        @RequestParam(required = false) String search
    ) {
        return ResponseEntity.ok(cryptoService.listActiveCryptos(search));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Afficher les détails d'une cryptomonnaie (BF06)")
    public ResponseEntity<CryptoResponse> getCrypto(@PathVariable Long id) {
        return ResponseEntity.ok(cryptoService.getCryptoById(id));
    }

    @GetMapping("/{id}/chart")
    @Operation(summary = "Récupérer les données historiques pour les graphiques (BF06)")
    public ResponseEntity<CryptoChartResponse> getChart(
        @PathVariable Long id,
        @RequestParam(defaultValue = "7") int days
    ) {
        return ResponseEntity.ok(cryptoService.getCryptoChart(id, days));
    }

    @PostMapping("/refresh")
    @Operation(summary = "Actualiser les prix depuis CoinGecko (BF05)")
    public ResponseEntity<Map<String, Object>> refreshPrices() {
        int updated = cryptoService.refreshMarketPrices();
        return ResponseEntity.ok(Map.of("updated", updated));
    }
}

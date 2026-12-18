package com.cryptotrack.controller;

import com.cryptotrack.dto.CryptoDto.CryptoResponse;
import com.cryptotrack.service.FavoriteService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/favorites")
@Tag(name = "Favoris", description = "Gestion des cryptomonnaies favorites (BF07)")
public class FavoriteController {

    private final FavoriteService favoriteService;

    public FavoriteController(FavoriteService favoriteService) {
        this.favoriteService = favoriteService;
    }

    @GetMapping
    @Operation(summary = "Lister les cryptomonnaies favorites de l'utilisateur")
    public ResponseEntity<List<CryptoResponse>> listFavorites() {
        return ResponseEntity.ok(favoriteService.listFavorites());
    }

    @PostMapping("/{cryptoId}")
    @Operation(summary = "Ajouter une cryptomonnaie aux favoris (BF07)")
    public ResponseEntity<CryptoResponse> addFavorite(@PathVariable Long cryptoId) {
        return ResponseEntity.ok(favoriteService.addFavorite(cryptoId));
    }

    @DeleteMapping("/{cryptoId}")
    @Operation(summary = "Supprimer une cryptomonnaie des favoris (BF07)")
    public ResponseEntity<Void> removeFavorite(@PathVariable Long cryptoId) {
        favoriteService.removeFavorite(cryptoId);
        return ResponseEntity.noContent().build();
    }
}

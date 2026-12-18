package com.cryptotrack.controller;

import com.cryptotrack.dto.AdminDto.*;
import com.cryptotrack.dto.CryptoDto.AdminCryptoRequest;
import com.cryptotrack.dto.CryptoDto.CryptoResponse;
import com.cryptotrack.service.AdminService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin")
@PreAuthorize("hasRole('ADMIN')")
@Tag(name = "Administration", description = "Gestion des utilisateurs, du catalogue crypto et des statistiques globales (BF13)")
public class AdminController {

    private final AdminService adminService;

    public AdminController(AdminService adminService) {
        this.adminService = adminService;
    }

    @GetMapping("/users")
    @Operation(summary = "Lister tous les utilisateurs (BF13)")
    public ResponseEntity<List<AdminUserResponse>> listUsers() {
        return ResponseEntity.ok(adminService.listAllUsers());
    }

    @PatchMapping("/users/{id}/status")
    @Operation(summary = "Activer ou désactiver un compte utilisateur (BF13)")
    public ResponseEntity<AdminUserResponse> updateUserStatus(
        @PathVariable Long id,
        @Valid @RequestBody UpdateUserStatusRequest request
    ) {
        return ResponseEntity.ok(adminService.updateUserStatus(id, request));
    }

    @PatchMapping("/users/{id}/role")
    @Operation(summary = "Modifier le rôle d'un utilisateur (BF13)")
    public ResponseEntity<AdminUserResponse> updateUserRole(
        @PathVariable Long id,
        @Valid @RequestBody UpdateUserRoleRequest request
    ) {
        return ResponseEntity.ok(adminService.updateUserRole(id, request));
    }

    @GetMapping("/cryptos")
    @Operation(summary = "Lister tout le catalogue des cryptomonnaies (actives et inactives)")
    public ResponseEntity<List<CryptoResponse>> listAllCryptos() {
        return ResponseEntity.ok(adminService.listAllCryptos());
    }

    @PostMapping("/cryptos")
    @Operation(summary = "Ajouter une cryptomonnaie au catalogue (BF13)")
    public ResponseEntity<CryptoResponse> createCrypto(@Valid @RequestBody AdminCryptoRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(adminService.createCrypto(request));
    }

    @PutMapping("/cryptos/{id}")
    @Operation(summary = "Modifier une cryptomonnaie du catalogue (BF13)")
    public ResponseEntity<CryptoResponse> updateCrypto(
        @PathVariable Long id,
        @Valid @RequestBody AdminCryptoRequest request
    ) {
        return ResponseEntity.ok(adminService.updateCrypto(id, request));
    }

    @DeleteMapping("/cryptos/{id}")
    @Operation(summary = "Supprimer une cryptomonnaie du catalogue (BF13)")
    public ResponseEntity<Void> deleteCrypto(@PathVariable Long id) {
        adminService.deleteCrypto(id);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/cryptos/sync")
    @Operation(summary = "Forcer une synchronisation immédiate avec CoinGecko")
    public ResponseEntity<Map<String, Object>> syncNow() {
        int updated = adminService.syncMarketNow();
        return ResponseEntity.ok(Map.of("updated", updated));
    }

    @GetMapping("/stats")
    @Operation(summary = "Consulter les statistiques générales de l'application (BF13)")
    public ResponseEntity<AdminStatsResponse> getStats() {
        return ResponseEntity.ok(adminService.getApplicationStats());
    }
}

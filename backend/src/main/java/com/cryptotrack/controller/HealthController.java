package com.cryptotrack.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.Map;

@RestController
@RequestMapping("/api/health")
@Tag(name = "Système", description = "Vérification de disponibilité de l'API")
public class HealthController {

    @GetMapping
    @Operation(summary = "Vérifier l'état du backend CryptoTrack")
    public Map<String, Object> health() {
        return Map.of(
            "status", "UP",
            "service", "cryptotrack-backend",
            "timestamp", Instant.now().toString()
        );
    }
}

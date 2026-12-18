package com.cryptotrack.service;

import com.cryptotrack.dto.AuthDto.*;
import com.cryptotrack.entity.Portfolio;
import com.cryptotrack.entity.Role;
import com.cryptotrack.entity.User;
import com.cryptotrack.exception.ConflictException;
import com.cryptotrack.repository.PortfolioRepository;
import com.cryptotrack.repository.UserRepository;
import com.cryptotrack.security.JwtService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PortfolioRepository portfolioRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;
    private final UserService userService;
    private final BigDecimal defaultInitialBalance;

    public AuthService(
        UserRepository userRepository,
        PortfolioRepository portfolioRepository,
        PasswordEncoder passwordEncoder,
        AuthenticationManager authenticationManager,
        JwtService jwtService,
        UserService userService,
        @Value("${app.portfolio.default-initial-balance:10000.00}") BigDecimal defaultInitialBalance
    ) {
        this.userRepository = userRepository;
        this.portfolioRepository = portfolioRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
        this.userService = userService;
        this.defaultInitialBalance = defaultInitialBalance;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String normalizedEmail = request.email().trim().toLowerCase();
        if (userRepository.existsByEmailIgnoreCase(normalizedEmail)) {
            throw new ConflictException("Un compte existe déjà avec cet email");
        }

        User user = new User();
        user.setFullName(request.fullName().trim());
        user.setEmail(normalizedEmail);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setRole(Role.USER);
        user.setEnabled(true);
        user.setPreferredCurrency(
            request.preferredCurrency() != null && !request.preferredCurrency().isBlank()
                ? request.preferredCurrency().trim().toUpperCase()
                : "USD"
        );
        user = userRepository.save(user);

        // Create default virtual portfolio for new user (BF08)
        Portfolio defaultPortfolio = new Portfolio();
        defaultPortfolio.setUser(user);
        defaultPortfolio.setName("Portefeuille Principal");
        defaultPortfolio.setDescription("Portefeuille virtuel créé automatiquement à l'inscription");
        defaultPortfolio.setInitialBalance(defaultInitialBalance);
        defaultPortfolio.setCashBalance(defaultInitialBalance);
        portfolioRepository.save(defaultPortfolio);

        String token = jwtService.generateToken(user);
        return new AuthResponse(token, "Bearer", jwtService.getExpirationMs(), userService.toDto(user));
    }

    public AuthResponse login(LoginRequest request) {
        String normalizedEmail = request.email().trim().toLowerCase();
        authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(normalizedEmail, request.password())
        );

        User user = userRepository.findByEmailIgnoreCase(normalizedEmail)
            .orElseThrow();
        String token = jwtService.generateToken(user);
        return new AuthResponse(token, "Bearer", jwtService.getExpirationMs(), userService.toDto(user));
    }
}

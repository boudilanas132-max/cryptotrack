package com.cryptotrack.service;

import com.cryptotrack.dto.PortfolioDto.*;
import com.cryptotrack.dto.TransactionDto.*;
import com.cryptotrack.entity.*;
import com.cryptotrack.exception.BadRequestException;
import com.cryptotrack.exception.ResourceNotFoundException;
import com.cryptotrack.repository.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

@Service
public class PortfolioService {

    private final PortfolioRepository portfolioRepository;
    private final PortfolioHoldingRepository holdingRepository;
    private final TransactionRepository transactionRepository;
    private final CryptocurrencyRepository cryptocurrencyRepository;
    private final UserService userService;
    private final BigDecimal defaultInitialBalance;

    public PortfolioService(
        PortfolioRepository portfolioRepository,
        PortfolioHoldingRepository holdingRepository,
        TransactionRepository transactionRepository,
        CryptocurrencyRepository cryptocurrencyRepository,
        UserService userService,
        @Value("${app.portfolio.default-initial-balance:10000.00}") BigDecimal defaultInitialBalance
    ) {
        this.portfolioRepository = portfolioRepository;
        this.holdingRepository = holdingRepository;
        this.transactionRepository = transactionRepository;
        this.cryptocurrencyRepository = cryptocurrencyRepository;
        this.userService = userService;
        this.defaultInitialBalance = defaultInitialBalance;
    }

    @Transactional(readOnly = true)
    public List<PortfolioResponse> listMyPortfolios() {
        User user = userService.getCurrentUser();
        return portfolioRepository.findByUserIdOrderByCreatedAtAsc(user.getId())
            .stream()
            .map(this::toPortfolioResponse)
            .toList();
    }

    @Transactional(readOnly = true)
    public PortfolioResponse getPortfolio(Long portfolioId) {
        return toPortfolioResponse(findOwnedPortfolio(portfolioId));
    }

    @Transactional
    public PortfolioResponse createPortfolio(CreatePortfolioRequest request) {
        User user = userService.getCurrentUser();
        BigDecimal initial = request.initialBalance() != null
            ? request.initialBalance().setScale(4, RoundingMode.HALF_UP)
            : defaultInitialBalance.setScale(4, RoundingMode.HALF_UP);

        Portfolio portfolio = new Portfolio();
        portfolio.setUser(user);
        portfolio.setName(request.name().trim());
        portfolio.setDescription(request.description() != null ? request.description().trim() : null);
        portfolio.setInitialBalance(initial);
        portfolio.setCashBalance(initial);
        return toPortfolioResponse(portfolioRepository.save(portfolio));
    }

    @Transactional
    public PortfolioResponse updatePortfolio(Long portfolioId, UpdatePortfolioRequest request) {
        Portfolio portfolio = findOwnedPortfolio(portfolioId);
        portfolio.setName(request.name().trim());
        portfolio.setDescription(request.description() != null ? request.description().trim() : null);
        return toPortfolioResponse(portfolioRepository.save(portfolio));
    }

    @Transactional
    public void deletePortfolio(Long portfolioId) {
        Portfolio portfolio = findOwnedPortfolio(portfolioId);
        List<Portfolio> all = portfolioRepository.findByUserIdOrderByCreatedAtAsc(portfolio.getUser().getId());
        if (all.size() <= 1) {
            throw new BadRequestException("Vous devez conserver au moins un portefeuille virtuel");
        }
        portfolioRepository.delete(portfolio);
    }

    @Transactional
    public PortfolioResponse resetPortfolio(Long portfolioId) {
        Portfolio portfolio = findOwnedPortfolio(portfolioId);
        portfolio.getHoldings().clear();
        portfolio.getTransactions().clear();
        holdingRepository.deleteByPortfolioId(portfolioId);
        transactionRepository.deleteByPortfolioId(portfolioId);
        portfolio.setCashBalance(portfolio.getInitialBalance());
        return toPortfolioResponse(portfolioRepository.save(portfolio));
    }

    @Transactional
    public TransactionResponse executeTrade(Long portfolioId, TradeRequest request) {
        Portfolio portfolio = findOwnedPortfolio(portfolioId);
        Cryptocurrency crypto = cryptocurrencyRepository.findById(request.cryptoId())
            .orElseThrow(() -> new ResourceNotFoundException("Cryptomonnaie introuvable"));

        if (!crypto.isActive()) {
            throw new BadRequestException("Cette cryptomonnaie n'est actuellement pas disponible pour la simulation");
        }
        BigDecimal unitPrice = crypto.getCurrentPrice();
        if (unitPrice == null || unitPrice.compareTo(BigDecimal.ZERO) <= 0) {
            throw new BadRequestException("Prix indisponible pour " + crypto.getSymbol());
        }

        BigDecimal quantity = request.quantity().setScale(10, RoundingMode.HALF_UP);
        BigDecimal totalAmount = quantity.multiply(unitPrice).setScale(4, RoundingMode.HALF_UP);
        if (totalAmount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new BadRequestException("Le montant total de la transaction est trop faible");
        }

        if (request.type() == TransactionType.BUY) {
            executeBuy(portfolio, crypto, quantity, unitPrice, totalAmount);
        } else {
            executeSell(portfolio, crypto, quantity, totalAmount);
        }

        Transaction tx = new Transaction();
        tx.setPortfolio(portfolio);
        tx.setCryptocurrency(crypto);
        tx.setType(request.type());
        tx.setQuantity(quantity);
        tx.setUnitPrice(unitPrice);
        tx.setTotalAmount(totalAmount);
        tx.setNote(request.note() != null && !request.note().isBlank() ? request.note().trim() : null);

        portfolioRepository.save(portfolio);
        tx = transactionRepository.save(tx);
        return toTransactionResponse(tx);
    }

    private void executeBuy(Portfolio portfolio, Cryptocurrency crypto, BigDecimal quantity, BigDecimal unitPrice, BigDecimal totalAmount) {
        if (portfolio.getCashBalance().compareTo(totalAmount) < 0) {
            throw new BadRequestException("Solde virtuel insuffisant (disponible: $" +
                portfolio.getCashBalance().setScale(2, RoundingMode.HALF_UP) + ", requis: $" +
                totalAmount.setScale(2, RoundingMode.HALF_UP) + ")");
        }

        portfolio.setCashBalance(portfolio.getCashBalance().subtract(totalAmount));

        PortfolioHolding holding = holdingRepository.findByPortfolioIdAndCryptocurrencyId(portfolio.getId(), crypto.getId())
            .orElseGet(() -> {
                PortfolioHolding h = new PortfolioHolding();
                h.setPortfolio(portfolio);
                h.setCryptocurrency(crypto);
                h.setQuantity(BigDecimal.ZERO);
                h.setAverageBuyPrice(BigDecimal.ZERO);
                return h;
            });

        BigDecimal oldQty = holding.getQuantity();
        BigDecimal oldCost = oldQty.multiply(holding.getAverageBuyPrice());
        BigDecimal newCost = quantity.multiply(unitPrice);
        BigDecimal newQty = oldQty.add(quantity);
        BigDecimal newAvgPrice = oldCost.add(newCost).divide(newQty, 8, RoundingMode.HALF_UP);

        holding.setQuantity(newQty);
        holding.setAverageBuyPrice(newAvgPrice);
        holdingRepository.save(holding);
    }

    private void executeSell(Portfolio portfolio, Cryptocurrency crypto, BigDecimal quantity, BigDecimal totalAmount) {
        PortfolioHolding holding = holdingRepository.findByPortfolioIdAndCryptocurrencyId(portfolio.getId(), crypto.getId())
            .orElseThrow(() -> new BadRequestException("Vous ne possédez pas de " + crypto.getSymbol() + " dans ce portefeuille"));

        if (holding.getQuantity().compareTo(quantity) < 0) {
            throw new BadRequestException("Quantité insuffisante (disponible: " +
                holding.getQuantity().stripTrailingZeros().toPlainString() + " " + crypto.getSymbol() + ")");
        }

        portfolio.setCashBalance(portfolio.getCashBalance().add(totalAmount));
        BigDecimal remaining = holding.getQuantity().subtract(quantity);
        if (remaining.compareTo(new BigDecimal("0.00000001")) < 0) {
            holdingRepository.delete(holding);
        } else {
            holding.setQuantity(remaining);
            holdingRepository.save(holding);
        }
    }

    @Transactional(readOnly = true)
    public List<TransactionResponse> getPortfolioTransactions(Long portfolioId, TransactionType type) {
        findOwnedPortfolio(portfolioId);
        List<Transaction> list = type == null
            ? transactionRepository.findByPortfolioIdOrderByExecutedAtDesc(portfolioId)
            : transactionRepository.findByPortfolioIdAndTypeOrderByExecutedAtDesc(portfolioId, type);
        return list.stream().map(this::toTransactionResponse).toList();
    }

    @Transactional(readOnly = true)
    public List<TransactionResponse> getAllMyTransactions(TransactionType type) {
        User user = userService.getCurrentUser();
        List<Transaction> list = type == null
            ? transactionRepository.findByPortfolioUserIdOrderByExecutedAtDesc(user.getId())
            : transactionRepository.findByPortfolioUserIdAndTypeOrderByExecutedAtDesc(user.getId(), type);
        return list.stream().map(this::toTransactionResponse).toList();
    }

    @Transactional(readOnly = true)
    public PortfolioStatsResponse getPortfolioStats(Long portfolioId) {
        Portfolio portfolio = findOwnedPortfolio(portfolioId);
        PortfolioResponse summary = toPortfolioResponse(portfolio);
        List<HoldingResponse> holdings = summary.holdings();

        HoldingResponse best = holdings.stream()
            .max(Comparator.comparing(HoldingResponse::profitLossPercentage))
            .orElse(null);
        HoldingResponse worst = holdings.stream()
            .min(Comparator.comparing(HoldingResponse::profitLossPercentage))
            .orElse(null);

        List<AllocationItemDto> allocations = new ArrayList<>();
        BigDecimal totalVal = summary.totalValue();
        if (totalVal.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal cashPct = summary.cashBalance()
                .multiply(BigDecimal.valueOf(100))
                .divide(totalVal, 2, RoundingMode.HALF_UP);
            allocations.add(new AllocationItemDto("Liquidités USD", "USD", summary.cashBalance(), cashPct));
            for (HoldingResponse h : holdings) {
                allocations.add(new AllocationItemDto(h.name(), h.symbol(), h.currentValue(), h.allocationPercentage()));
            }
        }

        int txCount = transactionRepository.findByPortfolioIdOrderByExecutedAtDesc(portfolioId).size();

        return new PortfolioStatsResponse(
            summary.id(),
            summary.name(),
            summary.cashBalance(),
            summary.initialBalance(),
            summary.holdingsValue(),
            summary.totalValue(),
            summary.totalProfitLoss(),
            summary.totalProfitLossPercentage(),
            txCount,
            holdings.size(),
            best,
            worst,
            allocations
        );
    }

    private Portfolio findOwnedPortfolio(Long portfolioId) {
        User user = userService.getCurrentUser();
        return portfolioRepository.findByIdAndUserId(portfolioId, user.getId())
            .orElseThrow(() -> new ResourceNotFoundException("Portefeuille introuvable"));
    }

    private PortfolioResponse toPortfolioResponse(Portfolio portfolio) {
        List<PortfolioHolding> rawHoldings = holdingRepository.findByPortfolioId(portfolio.getId());

        BigDecimal holdingsValue = BigDecimal.ZERO;
        for (PortfolioHolding h : rawHoldings) {
            BigDecimal price = h.getCryptocurrency().getCurrentPrice() != null
                ? h.getCryptocurrency().getCurrentPrice()
                : BigDecimal.ZERO;
            holdingsValue = holdingsValue.add(h.getQuantity().multiply(price));
        }
        holdingsValue = holdingsValue.setScale(4, RoundingMode.HALF_UP);
        BigDecimal totalValue = portfolio.getCashBalance().add(holdingsValue).setScale(4, RoundingMode.HALF_UP);

        final BigDecimal safeTotal = totalValue;
        List<HoldingResponse> holdingDtos = rawHoldings.stream().map(h -> {
            Cryptocurrency c = h.getCryptocurrency();
            BigDecimal currentPrice = c.getCurrentPrice() != null ? c.getCurrentPrice() : BigDecimal.ZERO;
            BigDecimal currentVal = h.getQuantity().multiply(currentPrice).setScale(4, RoundingMode.HALF_UP);
            BigDecimal investedVal = h.getQuantity().multiply(h.getAverageBuyPrice()).setScale(4, RoundingMode.HALF_UP);
            BigDecimal pnl = currentVal.subtract(investedVal).setScale(4, RoundingMode.HALF_UP);
            BigDecimal pnlPct = investedVal.compareTo(BigDecimal.ZERO) > 0
                ? pnl.multiply(BigDecimal.valueOf(100)).divide(investedVal, 2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;
            BigDecimal allocPct = safeTotal.compareTo(BigDecimal.ZERO) > 0
                ? currentVal.multiply(BigDecimal.valueOf(100)).divide(safeTotal, 2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

            return new HoldingResponse(
                h.getId(),
                c.getId(),
                c.getCoingeckoId(),
                c.getSymbol(),
                c.getName(),
                c.getImageUrl(),
                h.getQuantity(),
                h.getAverageBuyPrice(),
                currentPrice,
                currentVal,
                investedVal,
                pnl,
                pnlPct,
                allocPct
            );
        }).toList();

        BigDecimal initial = portfolio.getInitialBalance();
        BigDecimal totalPnl = totalValue.subtract(initial).setScale(4, RoundingMode.HALF_UP);
        BigDecimal totalPnlPct = initial.compareTo(BigDecimal.ZERO) > 0
            ? totalPnl.multiply(BigDecimal.valueOf(100)).divide(initial, 2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;

        return new PortfolioResponse(
            portfolio.getId(),
            portfolio.getName(),
            portfolio.getDescription(),
            portfolio.getCashBalance().setScale(4, RoundingMode.HALF_UP),
            initial.setScale(4, RoundingMode.HALF_UP),
            holdingsValue,
            totalValue,
            totalPnl,
            totalPnlPct,
            holdingDtos,
            portfolio.getCreatedAt(),
            portfolio.getUpdatedAt()
        );
    }

    private TransactionResponse toTransactionResponse(Transaction t) {
        Cryptocurrency c = t.getCryptocurrency();
        return new TransactionResponse(
            t.getId(),
            t.getPortfolio().getId(),
            t.getPortfolio().getName(),
            c.getId(),
            c.getSymbol(),
            c.getName(),
            c.getImageUrl(),
            t.getType(),
            t.getQuantity(),
            t.getUnitPrice(),
            t.getTotalAmount(),
            t.getExecutedAt(),
            t.getNote()
        );
    }
}

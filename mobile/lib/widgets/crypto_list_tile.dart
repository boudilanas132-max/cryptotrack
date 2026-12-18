import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/crypto_model.dart';
import 'crypto_icon.dart';
import 'price_change_badge.dart';

class CryptoListTile extends StatelessWidget {
  final CryptoModel crypto;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;

  const CryptoListTile({
    super.key,
    required this.crypto,
    required this.onTap,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CryptoIcon(symbol: crypto.symbol, imageUrl: crypto.imageUrl, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            crypto.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (crypto.marketCapRank != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '#${crypto.marketCapRank}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${crypto.symbol} · Cap ${Formatters.compactCurrency(crypto.marketCap)}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.currency(crypto.currentPrice),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  PriceChangeBadge(changePercent: crypto.priceChangePercentage24h, compact: true),
                ],
              ),
              if (onToggleFavorite != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(
                    crypto.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: crypto.isFavorite ? AppTheme.warningAmber : AppTheme.textSecondary,
                  ),
                  onPressed: onToggleFavorite,
                  tooltip: crypto.isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

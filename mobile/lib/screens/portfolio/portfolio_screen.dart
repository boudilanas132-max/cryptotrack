import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/crypto_model.dart';
import '../../models/portfolio_model.dart';
import '../../providers/market_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/crypto_icon.dart';
import '../../widgets/price_change_badge.dart';
import '../../widgets/trade_bottom_sheet.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  static const _chartColors = [
    AppTheme.primaryTeal,
    AppTheme.primaryBlue,
    Color(0xFF9C27B0),
    Color(0xFFFFB74D),
    Color(0xFF00E676),
    Color(0xFFFF5252),
  ];

  Future<void> _showCreatePortfolioDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final balanceCtrl = TextEditingController(text: '10000');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Nouveau portefeuille virtuel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nom du portefeuille'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description (optionnel)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: balanceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Capital virtuel initial (USD)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final initial = double.tryParse(balanceCtrl.text) ?? 10000.0;
              if (name.length < 2) return;
              final ok = await context.read<PortfolioProvider>().createPortfolio(
                    name: name,
                    description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                    initialBalance: initial < 100 ? 100 : initial,
                  );
              if (ctx.mounted && ok) Navigator.pop(ctx);
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    descCtrl.dispose();
    balanceCtrl.dispose();
  }

  Future<void> _confirmReset(BuildContext context, PortfolioModel portfolio) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Réinitialiser le portefeuille ?'),
        content: Text(
          'Les positions et l\'historique de "${portfolio.name}" seront effacés et le solde reviendra à ${Formatters.currency(portfolio.initialBalance)}.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warningAmber),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<PortfolioProvider>().resetPortfolio(portfolio.id);
    }
  }

  Future<void> _openQuickTradeSelector(BuildContext context, {required String type}) async {
    final cryptos = context.read<MarketProvider>().allCryptos;
    if (cryptos.isEmpty) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: cryptos.length + 1,
        itemBuilder: (ctx, idx) {
          if (idx == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                type == 'BUY' ? 'Choisir une crypto à acheter' : 'Choisir une crypto à vendre',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            );
          }
          final crypto = cryptos[idx - 1];
          return ListTile(
            leading: CryptoIcon(symbol: crypto.symbol, imageUrl: crypto.imageUrl, size: 36),
            title: Text(crypto.name),
            subtitle: Text(crypto.symbol),
            trailing: Text(Formatters.currency(crypto.currentPrice), style: const TextStyle(fontWeight: FontWeight.w700)),
            onTap: () {
              Navigator.pop(ctx);
              showTradeBottomSheet(context, crypto: crypto, initialType: type);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final portfolioProvider = context.watch<PortfolioProvider>();
    final market = context.watch<MarketProvider>();
    final portfolio = portfolioProvider.selectedPortfolio;
    final stats = portfolioProvider.stats;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portefeuille Virtuel', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Nouveau portefeuille',
            onPressed: () => _showCreatePortfolioDialog(context),
          ),
          if (portfolio != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'reset') {
                  await _confirmReset(context, portfolio);
                } else if (value == 'delete') {
                  final ok = await portfolioProvider.deletePortfolio(portfolio.id);
                  if (!ok && context.mounted && portfolioProvider.error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(backgroundColor: AppTheme.lossRed, content: Text(portfolioProvider.error!)),
                    );
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'reset', child: Text('Réinitialiser le solde')),
                if (portfolioProvider.portfolios.length > 1)
                  const PopupMenuItem(value: 'delete', child: Text('Supprimer le portefeuille')),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => portfolioProvider.loadPortfolios(),
        child: portfolio == null
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  if (portfolioProvider.portfolios.length > 1)
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: portfolioProvider.portfolios.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final p = portfolioProvider.portfolios[idx];
                          final selected = p.id == portfolio.id;
                          return ChoiceChip(
                            label: Text(p.name),
                            selected: selected,
                            selectedColor: AppTheme.primaryTeal.withValues(alpha: 0.25),
                            onSelected: (_) => portfolioProvider.selectPortfolio(p.id),
                          );
                        },
                      ),
                    ),
                  if (portfolioProvider.portfolios.length > 1) const SizedBox(height: 12),

                  // Summary Value Card (BF12)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF102A3A), Color(0xFF131A2C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              portfolio.name,
                              style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                            ),
                            PriceChangeBadge(changePercent: portfolio.totalProfitLossPercentage),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          Formatters.currency(portfolio.totalValue),
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'P&L : ${portfolio.totalProfitLoss >= 0 ? '+' : ''}${Formatters.currency(portfolio.totalProfitLoss)}',
                          style: TextStyle(
                            color: portfolio.totalProfitLoss >= 0 ? AppTheme.gainGreen : AppTheme.lossRed,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                label: 'Liquidités USD',
                                value: Formatters.currency(portfolio.cashBalance),
                              ),
                            ),
                            Expanded(
                              child: _MiniStat(
                                label: 'Actifs Crypto',
                                value: Formatters.currency(portfolio.holdingsValue),
                              ),
                            ),
                            Expanded(
                              child: _MiniStat(
                                label: 'Capital Initial',
                                value: Formatters.currency(portfolio.initialBalance),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Trade Buttons (BF09, BF10)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.gainGreen,
                            foregroundColor: Colors.black,
                          ),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Acheter'),
                          onPressed: () => _openQuickTradeSelector(context, type: 'BUY'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.surfaceLight,
                            foregroundColor: AppTheme.textPrimary,
                          ),
                          icon: const Icon(Icons.remove_rounded),
                          label: const Text('Vendre'),
                          onPressed: () => _openQuickTradeSelector(context, type: 'SELL'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Allocation Donut & Performance Highlights (BF12)
                  if (stats != null && stats.allocations.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Répartition & Performance',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                SizedBox(
                                  width: 125,
                                  height: 125,
                                  child: PieChart(
                                    PieChartData(
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 32,
                                      sections: List.generate(stats.allocations.length, (i) {
                                        final item = stats.allocations[i];
                                        return PieChartSectionData(
                                          value: item.percentage > 0 ? item.percentage : 0.1,
                                          color: _chartColors[i % _chartColors.length],
                                          radius: 22,
                                          showTitle: false,
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    children: List.generate(stats.allocations.length, (i) {
                                      final item = stats.allocations[i];
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 3),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                color: _chartColors[i % _chartColors.length],
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                item.symbol,
                                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                              ),
                                            ),
                                            Text(
                                              '${item.percentage.toStringAsFixed(1)}%',
                                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                            if (stats.bestPerformer != null) ...[
                              const Divider(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Meilleur actif', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                                  Text(
                                    '${stats.bestPerformer!.symbol} (${Formatters.percentage(stats.bestPerformer!.profitLossPercentage)})',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: stats.bestPerformer!.profitLossPercentage >= 0
                                          ? AppTheme.gainGreen
                                          : AppTheme.lossRed,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  const Text(
                    'Mes positions',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (portfolio.holdings.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(Icons.account_balance_wallet_outlined, size: 42, color: AppTheme.textSecondary),
                            const SizedBox(height: 8),
                            const Text(
                              'Aucune cryptomonnaie détenue',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Utilisez votre capital virtuel pour simuler votre premier achat.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...portfolio.holdings.map((h) {
                      final matchingCrypto = market.allCryptos.cast<CryptoModel?>().firstWhere(
                            (c) => c?.id == h.cryptoId,
                            orElse: () => null,
                          );
                      final pnlPositive = h.profitLoss >= 0;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          leading: CryptoIcon(symbol: h.symbol, imageUrl: h.imageUrl, size: 40),
                          title: Text(
                            '${h.name} (${h.symbol})',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${Formatters.quantity(h.quantity)} ${h.symbol} · PRU ${Formatters.currency(h.averageBuyPrice)}',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.currency(h.currentValue),
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                              ),
                              Text(
                                '${pnlPositive ? '+' : ''}${Formatters.currency(h.profitLoss)} (${Formatters.percentage(h.profitLossPercentage)})',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: pnlPositive ? AppTheme.gainGreen : AppTheme.lossRed,
                                ),
                              ),
                            ],
                          ),
                          onTap: matchingCrypto != null
                              ? () => showTradeBottomSheet(context, crypto: matchingCrypto, initialType: 'SELL')
                              : null,
                        ),
                      );
                    }),
                ],
              ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      ],
    );
  }
}

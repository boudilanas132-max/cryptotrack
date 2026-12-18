import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/crypto_icon.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PortfolioProvider>();
    final txs = provider.transactions;
    final currentFilter = provider.txTypeFilter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Toutes',
                  selected: currentFilter == null,
                  onTap: () => provider.setTransactionFilter(null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Achats (BUY)',
                  selected: currentFilter == 'BUY',
                  onTap: () => provider.setTransactionFilter('BUY'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Ventes (SELL)',
                  selected: currentFilter == 'SELL',
                  onTap: () => provider.setTransactionFilter('SELL'),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => provider.loadTransactions(),
              child: txs.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 110),
                        Icon(Icons.receipt_long_outlined, size: 60, color: AppTheme.textSecondary),
                        SizedBox(height: 12),
                        Center(
                          child: Text(
                            'Aucune transaction simulée',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: txs.length,
                      itemBuilder: (_, index) {
                        final tx = txs[index];
                        final color = tx.isBuy ? AppTheme.gainGreen : AppTheme.lossRed;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CryptoIcon(
                              symbol: tx.cryptoSymbol,
                              imageUrl: tx.cryptoImageUrl,
                              size: 40,
                            ),
                            title: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    tx.type,
                                    style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${Formatters.quantity(tx.quantity)} ${tx.cryptoSymbol}',
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 3),
                                Text(
                                  '${tx.portfolioName} · ${Formatters.currency(tx.unitPrice)} / u',
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                ),
                                Text(
                                  Formatters.dateTime(tx.executedAt),
                                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                ),
                                if (tx.note != null && tx.note!.isNotEmpty)
                                  Text(
                                    'Note : ${tx.note}',
                                    style: const TextStyle(fontSize: 11, color: AppTheme.primaryTeal),
                                  ),
                              ],
                            ),
                            trailing: Text(
                              '${tx.isBuy ? '-' : '+'}${Formatters.currency(tx.totalAmount)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: tx.isBuy ? AppTheme.textPrimary : AppTheme.gainGreen,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primaryTeal.withValues(alpha: 0.24),
      onSelected: (_) => onTap(),
    );
  }
}

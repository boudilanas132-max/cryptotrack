import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/crypto_model.dart';
import '../models/portfolio_model.dart';
import '../providers/portfolio_provider.dart';
import 'crypto_icon.dart';

Future<void> showTradeBottomSheet(
  BuildContext context, {
  required CryptoModel crypto,
  String initialType = 'BUY',
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _TradeBottomSheet(crypto: crypto, initialType: initialType),
  );
}

class _TradeBottomSheet extends StatefulWidget {
  final CryptoModel crypto;
  final String initialType;

  const _TradeBottomSheet({required this.crypto, required this.initialType});

  @override
  State<_TradeBottomSheet> createState() => _TradeBottomSheetState();
}

class _TradeBottomSheetState extends State<_TradeBottomSheet> {
  late String _type;
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();
  bool _submitting = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _quantity => double.tryParse(_qtyController.text.replaceAll(',', '.')) ?? 0;

  double _ownedQuantity(PortfolioModel? portfolio) {
    if (portfolio == null) return 0;
    final match = portfolio.holdings.where((h) => h.cryptoId == widget.crypto.id);
    return match.isNotEmpty ? match.first.quantity : 0;
  }

  void _applyPercentage(double fraction, PortfolioModel? portfolio) {
    if (portfolio == null || widget.crypto.currentPrice <= 0) return;
    double qty = 0;
    if (_type == 'BUY') {
      final usdToSpend = portfolio.cashBalance * fraction;
      qty = usdToSpend / widget.crypto.currentPrice;
    } else {
      qty = _ownedQuantity(portfolio) * fraction;
    }
    setState(() {
      _localError = null;
      _qtyController.text = qty > 0 ? qty.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '') : '';
    });
  }

  Future<void> _submit(PortfolioProvider provider, PortfolioModel? portfolio) async {
    if (portfolio == null) {
      setState(() => _localError = 'Aucun portefeuille disponible.');
      return;
    }
    if (_quantity <= 0) {
      setState(() => _localError = 'Veuillez saisir une quantité valide.');
      return;
    }

    final total = _quantity * widget.crypto.currentPrice;
    if (_type == 'BUY' && total > portfolio.cashBalance) {
      setState(() => _localError = 'Solde virtuel insuffisant.');
      return;
    }
    if (_type == 'SELL' && _quantity > _ownedQuantity(portfolio)) {
      setState(() => _localError = 'Quantité détenue insuffisante.');
      return;
    }

    setState(() {
      _submitting = true;
      _localError = null;
    });

    final tx = await provider.executeTrade(
      portfolioId: portfolio.id,
      cryptoId: widget.crypto.id,
      type: _type,
      quantity: _quantity,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (tx != null) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _type == 'BUY' ? AppTheme.gainGreen : AppTheme.primaryBlue,
          content: Text(
            '${_type == 'BUY' ? 'Achat' : 'Vente'} simulé(e) : ${Formatters.quantity(tx.quantity)} ${tx.cryptoSymbol} (${Formatters.currency(tx.totalAmount)})',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
          ),
        ),
      );
    } else {
      setState(() => _localError = provider.error ?? 'Échec de la simulation');
    }
  }

  @override
  Widget build(BuildContext context) {
    final portfolioProvider = context.watch<PortfolioProvider>();
    final portfolio = portfolioProvider.selectedPortfolio;
    final ownedQty = _ownedQuantity(portfolio);
    final totalUsd = _quantity * widget.crypto.currentPrice;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CryptoIcon(symbol: widget.crypto.symbol, imageUrl: widget.crypto.imageUrl, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Simulation ${widget.crypto.name}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Cours actuel : ${Formatters.currency(widget.crypto.currentPrice)}',
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Toggle BUY / SELL
            Row(
              children: [
                Expanded(
                  child: _TypeButton(
                    label: 'Acheter (BUY)',
                    selected: _type == 'BUY',
                    color: AppTheme.gainGreen,
                    onTap: () => setState(() {
                      _type = 'BUY';
                      _localError = null;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeButton(
                    label: 'Vendre (SELL)',
                    selected: _type == 'SELL',
                    color: AppTheme.lossRed,
                    onTap: () => setState(() {
                      _type = 'SELL';
                      _localError = null;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (portfolio != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          portfolio.name,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Cash : ${Formatters.currency(portfolio.cashBalance)}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Détenu',
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${Formatters.quantity(ownedQty)} ${widget.crypto.symbol}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            TextField(
              controller: _qtyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _localError = null),
              decoration: InputDecoration(
                labelText: 'Quantité (${widget.crypto.symbol})',
                hintText: 'Ex: 0.05',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [0.25, 0.50, 0.75, 1.0].map((pct) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        side: const BorderSide(color: AppTheme.borderSubtle),
                      ),
                      onPressed: () => _applyPercentage(pct, portfolio),
                      child: Text('${(pct * 100).toInt()}%', style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optionnel)',
                hintText: 'Ex: Achat long terme',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Montant total estimé', style: TextStyle(color: AppTheme.textSecondary)),
                Text(
                  Formatters.currency(totalUsd),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            if (_localError != null) ...[
              const SizedBox(height: 10),
              Text(_localError!, style: const TextStyle(color: AppTheme.lossRed, fontSize: 13)),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _type == 'BUY' ? AppTheme.gainGreen : AppTheme.lossRed,
                foregroundColor: Colors.black,
              ),
              onPressed: _submitting ? null : () => _submit(portfolioProvider, portfolio),
              child: _submitting
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(
                      _type == 'BUY'
                          ? 'Confirmer l\'achat simulé'
                          : 'Confirmer la vente simulée',
                    ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Remarque : simulation virtuelle uniquement, aucune transaction financière réelle.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : AppTheme.borderSubtle, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : AppTheme.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

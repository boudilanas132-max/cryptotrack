import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/crypto_model.dart';
import '../../providers/market_provider.dart';
import '../../widgets/crypto_icon.dart';
import '../../widgets/price_change_badge.dart';
import '../../widgets/trade_bottom_sheet.dart';

class CryptoDetailScreen extends StatefulWidget {
  final CryptoModel initialCrypto;

  const CryptoDetailScreen({super.key, required this.initialCrypto});

  @override
  State<CryptoDetailScreen> createState() => _CryptoDetailScreenState();
}

class _CryptoDetailScreenState extends State<CryptoDetailScreen> {
  int _selectedDays = 7;
  CryptoChartModel? _chart;
  bool _loadingChart = true;
  String? _chartError;

  @override
  void initState() {
    super.initState();
    _loadChart();
  }

  Future<void> _loadChart() async {
    setState(() {
      _loadingChart = true;
      _chartError = null;
    });
    try {
      final chart = await context.read<MarketProvider>().fetchChart(
            widget.initialCrypto.id,
            days: _selectedDays,
          );
      if (mounted) {
        setState(() {
          _chart = chart;
          _loadingChart = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _chartError = e.toString();
          _loadingChart = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final crypto = market.allCryptos.firstWhere(
      (c) => c.id == widget.initialCrypto.id,
      orElse: () => widget.initialCrypto,
    );
    final isPositive = crypto.priceChangePercentage24h >= 0;
    final chartColor = isPositive ? AppTheme.gainGreen : AppTheme.lossRed;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CryptoIcon(symbol: crypto.symbol, imageUrl: crypto.imageUrl, size: 28),
            const SizedBox(width: 10),
            Text('${crypto.name} (${crypto.symbol})'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              crypto.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: crypto.isFavorite ? AppTheme.warningAmber : AppTheme.textSecondary,
            ),
            onPressed: () => market.toggleFavorite(crypto),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Price Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Formatters.currency(crypto.currentPrice),
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      PriceChangeBadge(changePercent: crypto.priceChangePercentage24h),
                      const SizedBox(width: 10),
                      const Text('Variation 24h', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Chart Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Évolution du cours', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      if (_chart != null)
                        Text(
                          _chart!.source == 'coingecko' ? 'CoinGecko Live' : 'Cache local',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 210,
                    child: _loadingChart
                        ? const Center(child: CircularProgressIndicator())
                        : _chartError != null
                            ? Center(child: Text(_chartError!, style: const TextStyle(color: AppTheme.lossRed)))
                            : _buildChart(chartColor),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [1, 7, 30, 90, 365].map((days) {
                      final selected = _selectedDays == days;
                      final label = switch (days) {
                        1 => '24H',
                        7 => '7J',
                        30 => '1M',
                        90 => '3M',
                        _ => '1A',
                      };
                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        selectedColor: AppTheme.primaryTeal.withValues(alpha: 0.22),
                        onSelected: (_) {
                          setState(() => _selectedDays = days);
                          _loadChart();
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Market Metrics Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Statistiques du marché', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 12),
                  _MetricRow('Rang Market Cap', crypto.marketCapRank != null ? '#${crypto.marketCapRank}' : '-'),
                  _MetricRow('Capitalisation boursière', Formatters.compactCurrency(crypto.marketCap)),
                  _MetricRow('Volume 24h', Formatters.compactCurrency(crypto.totalVolume)),
                  _MetricRow('Plus haut 24h', Formatters.currency(crypto.high24h)),
                  _MetricRow('Plus bas 24h', Formatters.currency(crypto.low24h)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Action Buttons (BF09, BF10)
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.gainGreen,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: const Text('Acheter'),
                  onPressed: () => showTradeBottomSheet(context, crypto: crypto, initialType: 'BUY'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lossRed,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.sell_outlined),
                  label: const Text('Vendre'),
                  onPressed: () => showTradeBottomSheet(context, crypto: crypto, initialType: 'SELL'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart(Color color) {
    final points = _chart?.prices ?? [];
    if (points.isEmpty) {
      return const Center(child: Text('Données graphiques indisponibles'));
    }

    final spots = <FlSpot>[];
    double minY = double.infinity;
    double maxY = double.negativeInfinity;
    for (int i = 0; i < points.length; i++) {
      final y = points[i].price;
      spots.add(FlSpot(i.toDouble(), y));
      minY = math.min(minY, y);
      maxY = math.max(maxY, y);
    }
    final pad = (maxY - minY) * 0.08;
    if (pad == 0) {
      minY *= 0.98;
      maxY *= 1.02;
    } else {
      minY -= pad;
      maxY += pad;
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => const FlLine(color: AppTheme.borderSubtle, strokeWidth: 0.6),
        ),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minY: minY,
        maxY: maxY,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppTheme.surfaceLight,
            getTooltipItems: (touched) => touched
                .map((s) => LineTooltipItem(
                      Formatters.currency(s.y),
                      const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700),
                    ))
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

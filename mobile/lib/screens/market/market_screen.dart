import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../providers/market_provider.dart';
import '../../widgets/crypto_list_tile.dart';
import 'crypto_detail_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final cryptos = market.cryptos;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: AppTheme.brandGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.currency_bitcoin_rounded, size: 18, color: Color(0xFF041418)),
            ),
            const SizedBox(width: 10),
            const Text('Marché Crypto', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'Actualiser depuis CoinGecko',
            onPressed: market.isLoading ? null : () => market.refreshFromCoinGecko(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => market.refreshFromCoinGecko(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _searchController,
              onChanged: market.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Rechercher Bitcoin, ETH, SOL...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: market.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          market.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${cryptos.length} actifs disponibles',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
                if (market.lastSyncAt != null)
                  Row(
                    children: [
                      const Icon(Icons.circle, size: 8, color: AppTheme.gainGreen),
                      const SizedBox(width: 6),
                      Text(
                        'MàJ ${Formatters.dateTime(market.lastSyncAt!).split(' ').last}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (market.isLoading && cryptos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (market.error != null && cryptos.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off, size: 42, color: AppTheme.lossRed),
                      const SizedBox(height: 10),
                      Text(market.error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => market.loadMarket(),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              )
            else if (cryptos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: Text('Aucune cryptomonnaie trouvée', style: TextStyle(color: AppTheme.textSecondary)),
                ),
              )
            else
              ...cryptos.map(
                (crypto) => CryptoListTile(
                  crypto: crypto,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CryptoDetailScreen(initialCrypto: crypto)),
                  ),
                  onToggleFavorite: () => market.toggleFavorite(crypto),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/market_provider.dart';
import '../../widgets/crypto_list_tile.dart';
import '../market/crypto_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final favorites = market.allCryptos.where((c) => c.isFavorite).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Favoris', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await market.loadMarket();
          await market.loadFavorites();
        },
        child: favorites.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(Icons.star_border_rounded, size: 64, color: AppTheme.textSecondary),
                  SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Aucune cryptomonnaie favorite',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  SizedBox(height: 6),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Appuyez sur l\'étoile dans le marché pour suivre vos cryptomonnaies préférées.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final crypto = favorites[index];
                  return CryptoListTile(
                    crypto: crypto,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CryptoDetailScreen(initialCrypto: crypto)),
                    ),
                    onToggleFavorite: () => market.toggleFavorite(crypto),
                  );
                },
              ),
      ),
    );
  }
}

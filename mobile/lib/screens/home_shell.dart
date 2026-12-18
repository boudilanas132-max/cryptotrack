import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/portfolio_provider.dart';
import 'admin/admin_screen.dart';
import 'favorites/favorites_screen.dart';
import 'market/market_screen.dart';
import 'portfolio/portfolio_screen.dart';
import 'profile/profile_screen.dart';
import 'transactions/transactions_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isAdmin = context.read<AuthProvider>().user?.isAdmin ?? false;
      if (isAdmin) return;

      final market = context.read<MarketProvider>();
      final portfolio = context.read<PortfolioProvider>();
      market.loadMarket();
      market.loadFavorites();
      market.startAutoRefresh();
      portfolio.loadPortfolios();
      portfolio.loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.select<AuthProvider, bool>((a) => a.user?.isAdmin ?? false);

    if (isAdmin) {
      return const AdminScreen();
    }

    const screens = <Widget>[
      MarketScreen(),
      FavoritesScreen(),
      PortfolioScreen(),
      TransactionsScreen(),
      ProfileScreen(),
    ];

    const destinations = <NavigationDestination>[
      NavigationDestination(
        icon: Icon(Icons.candlestick_chart_outlined),
        selectedIcon: Icon(Icons.candlestick_chart),
        label: 'Marché',
      ),
      NavigationDestination(
        icon: Icon(Icons.star_outline_rounded),
        selectedIcon: Icon(Icons.star_rounded),
        label: 'Favoris',
      ),
      NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: 'Portefeuille',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Historique',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profil',
      ),
    ];

    final safeIndex = _selectedIndex >= screens.length ? 0 : _selectedIndex;

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: destinations,
      ),
    );
  }
}

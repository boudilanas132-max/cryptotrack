import 'package:cryptotrack/core/formatters.dart';
import 'package:cryptotrack/main.dart';
import 'package:cryptotrack/models/crypto_model.dart';
import 'package:cryptotrack/models/portfolio_model.dart';
import 'package:cryptotrack/models/user_model.dart';
import 'package:cryptotrack/providers/admin_provider.dart';
import 'package:cryptotrack/providers/auth_provider.dart';
import 'package:cryptotrack/providers/market_provider.dart';
import 'package:cryptotrack/providers/portfolio_provider.dart';
import 'package:cryptotrack/screens/home_shell.dart';
import 'package:cryptotrack/services/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthProvider extends AuthProvider {
  final UserModel _fakeUser;
  _FakeAuthProvider(this._fakeUser, ApiClient client) : super(apiClient: client);

  @override
  UserModel? get user => _fakeUser;

  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;
}

class _FakeAdminProvider extends AdminProvider {
  _FakeAdminProvider(ApiClient client) : super(apiClient: client);

  @override
  Future<void> loadDashboard() async {}
}

class _FakeMarketProvider extends MarketProvider {
  _FakeMarketProvider(ApiClient client) : super(apiClient: client);

  @override
  Future<void> loadMarket({bool silent = false}) async {}

  @override
  Future<void> loadFavorites() async {}

  @override
  void startAutoRefresh({Duration interval = const Duration(seconds: 45)}) {}
}

class _FakePortfolioProvider extends PortfolioProvider {
  _FakePortfolioProvider(ApiClient client) : super(apiClient: client);

  @override
  Future<void> loadPortfolios() async {}

  @override
  Future<void> loadTransactions({String? type}) async {}
}

void main() {
  test('Formatters format currency, compact cap, and percentages', () {
    expect(Formatters.currency(92450.5), '\$92,450.50');
    expect(Formatters.compactCurrency(1830000000000), '\$1.83 T');
    expect(Formatters.percentage(2.45), '+2.45%');
    expect(Formatters.percentage(-1.4), '-1.40%');
    expect(Formatters.quantity(0.0500), '0.05');
  });

  test('CryptoModel and PortfolioModel parse backend JSON cleanly', () {
    final crypto = CryptoModel.fromJson({
      'id': 1,
      'coingeckoId': 'bitcoin',
      'symbol': 'BTC',
      'name': 'Bitcoin',
      'currentPrice': 92450.0,
      'priceChangePercentage24h': 2.45,
      'marketCap': 1830000000000,
      'totalVolume': 41200000000,
      'high24h': 94000,
      'low24h': 90000,
      'marketCapRank': 1,
      'active': true,
      'isFavorite': true,
    });
    expect(crypto.symbol, 'BTC');
    expect(crypto.isFavorite, isTrue);

    final portfolio = PortfolioModel.fromJson({
      'id': 1,
      'name': 'Portefeuille Principal',
      'cashBalance': 5000.0,
      'initialBalance': 10000.0,
      'holdingsValue': 5500.0,
      'totalValue': 10500.0,
      'totalProfitLoss': 500.0,
      'totalProfitLossPercentage': 5.0,
      'holdings': [],
    });
    expect(portfolio.totalValue, 10500.0);
    expect(portfolio.totalProfitLossPercentage, 5.0);
  });

  testWidgets('LoginScreen renders CryptoTrack branding and validates fields', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final apiClient = ApiClient(baseUrl: 'http://localhost:8080');

    await tester.pumpWidget(CryptoTrackApp(apiClient: apiClient));
    await tester.pumpAndSettle();

    expect(find.text('CryptoTrack'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text('Email obligatoire'), findsOneWidget);
    expect(find.text('Mot de passe obligatoire'), findsOneWidget);
  });

  testWidgets('Admin user sees only AdminScreen without user navigation tabs', (WidgetTester tester) async {
    final client = ApiClient(baseUrl: 'http://localhost:8080');
    const adminUser = UserModel(
      id: 1,
      fullName: 'Admin',
      email: 'admin@cryptotrack.com',
      role: 'ADMIN',
      enabled: true,
      preferredCurrency: 'USD',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: _FakeAuthProvider(adminUser, client)),
          ChangeNotifierProvider<AdminProvider>.value(value: _FakeAdminProvider(client)),
          ChangeNotifierProvider<MarketProvider>.value(value: _FakeMarketProvider(client)),
          ChangeNotifierProvider<PortfolioProvider>.value(value: _FakePortfolioProvider(client)),
        ],
        child: const MaterialApp(home: HomeShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Administration'), findsOneWidget);
    expect(find.byTooltip('Se déconnecter'), findsOneWidget);
    expect(find.text('Marché'), findsNothing);
    expect(find.text('Favoris'), findsNothing);
    expect(find.text('Portefeuille'), findsNothing);
    expect(find.text('Historique'), findsNothing);
  });
}

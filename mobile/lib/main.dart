import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/api_config.dart';
import 'core/app_theme.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/market_provider.dart';
import 'providers/portfolio_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_shell.dart';
import 'services/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient(baseUrl: ApiConfig.defaultBaseUrl());
  runApp(CryptoTrackApp(apiClient: apiClient));
}

class CryptoTrackApp extends StatelessWidget {
  final ApiClient apiClient;

  const CryptoTrackApp({super.key, required this.apiClient});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider(create: (_) => AuthProvider(apiClient: apiClient)..initialize()),
        ChangeNotifierProvider(create: (_) => MarketProvider(apiClient: apiClient)),
        ChangeNotifierProvider(create: (_) => PortfolioProvider(apiClient: apiClient)),
        ChangeNotifierProvider(create: (_) => AdminProvider(apiClient: apiClient)),
      ],
      child: MaterialApp(
        title: 'CryptoTrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return auth.isAuthenticated ? const HomeShell() : const LoginScreen();
  }
}

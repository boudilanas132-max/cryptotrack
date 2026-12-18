import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/crypto_model.dart';
import '../services/api_client.dart';
import '../services/crypto_service.dart';

class MarketProvider extends ChangeNotifier {
  final CryptoService _cryptoService;
  Timer? _autoRefreshTimer;

  List<CryptoModel> _cryptos = [];
  List<CryptoModel> _favorites = [];
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;
  DateTime? _lastSyncAt;

  MarketProvider({required ApiClient apiClient}) : _cryptoService = CryptoService(apiClient);

  List<CryptoModel> get cryptos {
    if (_searchQuery.isEmpty) return _cryptos;
    final q = _searchQuery.toLowerCase();
    return _cryptos
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.symbol.toLowerCase().contains(q) ||
            c.coingeckoId.toLowerCase().contains(q))
        .toList();
  }

  List<CryptoModel> get allCryptos => _cryptos;
  List<CryptoModel> get favorites => _favorites;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get lastSyncAt => _lastSyncAt;

  void startAutoRefresh({Duration interval = const Duration(seconds: 45)}) {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      loadMarket(silent: true);
    });
  }

  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  Future<void> loadMarket({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      _cryptos = await _cryptoService.listCryptos();
      _lastSyncAt = DateTime.now();
      _error = null;
    } catch (e) {
      if (!silent) {
        _error = e.toString();
      }
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  Future<void> refreshFromCoinGecko() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _cryptoService.refreshPrices();
      _cryptos = await _cryptoService.listCryptos();
      _lastSyncAt = DateTime.now();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavorites() async {
    try {
      _favorites = await _cryptoService.listFavorites();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(CryptoModel crypto) async {
    final targetState = !crypto.isFavorite;
    // Optimistic UI update
    _cryptos = _cryptos.map((c) => c.id == crypto.id ? c.copyWith(isFavorite: targetState) : c).toList();
    if (targetState) {
      _favorites = [crypto.copyWith(isFavorite: true), ..._favorites.where((f) => f.id != crypto.id)];
    } else {
      _favorites = _favorites.where((f) => f.id != crypto.id).toList();
    }
    notifyListeners();

    try {
      if (targetState) {
        await _cryptoService.addFavorite(crypto.id);
      } else {
        await _cryptoService.removeFavorite(crypto.id);
      }
    } catch (e) {
      // Revert on error
      _cryptos = _cryptos.map((c) => c.id == crypto.id ? c.copyWith(isFavorite: !targetState) : c).toList();
      await loadFavorites();
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<CryptoChartModel> fetchChart(int cryptoId, {int days = 7}) {
    return _cryptoService.getCryptoChart(cryptoId, days: days);
  }

  Future<CryptoModel> fetchCryptoDetail(int cryptoId) {
    return _cryptoService.getCryptoDetail(cryptoId);
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}

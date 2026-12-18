import 'package:flutter/foundation.dart';
import '../models/admin_model.dart';
import '../models/crypto_model.dart';
import '../services/admin_service.dart';
import '../services/api_client.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _adminService;

  AdminStatsModel? _stats;
  List<AdminUserModel> _users = [];
  List<CryptoModel> _cryptos = [];
  bool _isLoading = false;
  String? _error;

  AdminProvider({required ApiClient apiClient}) : _adminService = AdminService(apiClient);

  AdminStatsModel? get stats => _stats;
  List<AdminUserModel> get users => _users;
  List<CryptoModel> get cryptos => _cryptos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _adminService.getStats(),
        _adminService.listUsers(),
        _adminService.listAllCryptos(),
      ]);
      _stats = results[0] as AdminStatsModel;
      _users = results[1] as List<AdminUserModel>;
      _cryptos = results[2] as List<CryptoModel>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleUserStatus(AdminUserModel user) async {
    _error = null;
    try {
      final updated = await _adminService.updateUserStatus(user.id, !user.enabled);
      _users = _users.map((u) => u.id == updated.id ? updated : u).toList();
      _stats = await _adminService.getStats();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleUserRole(AdminUserModel user) async {
    _error = null;
    final nextRole = user.role == 'ADMIN' ? 'USER' : 'ADMIN';
    try {
      final updated = await _adminService.updateUserRole(user.id, nextRole);
      _users = _users.map((u) => u.id == updated.id ? updated : u).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addCrypto({
    required String coingeckoId,
    required String symbol,
    required String name,
    double? currentPrice,
    int? rank,
  }) async {
    _error = null;
    try {
      await _adminService.createCrypto(
        coingeckoId: coingeckoId,
        symbol: symbol,
        name: name,
        currentPrice: currentPrice,
        marketCapRank: rank,
        active: true,
      );
      await loadDashboard();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleCryptoActive(CryptoModel crypto) async {
    _error = null;
    try {
      await _adminService.updateCrypto(
        crypto.id,
        coingeckoId: crypto.coingeckoId,
        symbol: crypto.symbol,
        name: crypto.name,
        imageUrl: crypto.imageUrl,
        currentPrice: crypto.currentPrice,
        marketCapRank: crypto.marketCapRank,
        active: !crypto.active,
      );
      await loadDashboard();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCrypto(int id) async {
    _error = null;
    try {
      await _adminService.deleteCrypto(id);
      await loadDashboard();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<int> syncNow() async {
    _error = null;
    try {
      final count = await _adminService.syncMarketNow();
      await loadDashboard();
      return count;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 0;
    }
  }
}

import 'package:flutter/foundation.dart';
import '../models/portfolio_model.dart';
import '../models/transaction_model.dart';
import '../services/api_client.dart';
import '../services/portfolio_service.dart';

class PortfolioProvider extends ChangeNotifier {
  final PortfolioService _portfolioService;

  List<PortfolioModel> _portfolios = [];
  int? _selectedPortfolioId;
  PortfolioStatsModel? _stats;
  List<TransactionModel> _transactions = [];
  String? _txTypeFilter;
  bool _isLoading = false;
  String? _error;

  PortfolioProvider({required ApiClient apiClient})
      : _portfolioService = PortfolioService(apiClient);

  List<PortfolioModel> get portfolios => _portfolios;
  PortfolioStatsModel? get stats => _stats;
  List<TransactionModel> get transactions => _transactions;
  String? get txTypeFilter => _txTypeFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  PortfolioModel? get selectedPortfolio {
    if (_portfolios.isEmpty) return null;
    if (_selectedPortfolioId != null) {
      final match = _portfolios.where((p) => p.id == _selectedPortfolioId);
      if (match.isNotEmpty) return match.first;
    }
    return _portfolios.first;
  }

  Future<void> selectPortfolio(int id) async {
    _selectedPortfolioId = id;
    notifyListeners();
    await loadStats(id);
  }

  Future<void> loadPortfolios() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _portfolios = await _portfolioService.listPortfolios();
      if (_portfolios.isNotEmpty) {
        final current = selectedPortfolio!;
        _selectedPortfolioId = current.id;
        _stats = await _portfolioService.getStats(current.id);
      } else {
        _stats = null;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStats(int portfolioId) async {
    try {
      _stats = await _portfolioService.getStats(portfolioId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createPortfolio({
    required String name,
    String? description,
    double initialBalance = 10000.0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final created = await _portfolioService.createPortfolio(
        name: name,
        description: description,
        initialBalance: initialBalance,
      );
      _selectedPortfolioId = created.id;
      await loadPortfolios();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPortfolio(int portfolioId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _portfolioService.resetPortfolio(portfolioId);
      await loadPortfolios();
      await loadTransactions();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePortfolio(int portfolioId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _portfolioService.deletePortfolio(portfolioId);
      _selectedPortfolioId = null;
      await loadPortfolios();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<TransactionModel?> executeTrade({
    required int portfolioId,
    required int cryptoId,
    required String type,
    required double quantity,
    String? note,
  }) async {
    _error = null;
    try {
      final tx = await _portfolioService.executeTrade(
        portfolioId: portfolioId,
        cryptoId: cryptoId,
        type: type,
        quantity: quantity,
        note: note,
      );
      await loadPortfolios();
      await loadTransactions();
      return tx;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> loadTransactions({String? type}) async {
    if (type != null || _txTypeFilter == null) {
      _txTypeFilter = type;
    }
    try {
      _transactions = await _portfolioService.listAllMyTransactions(type: _txTypeFilter);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> setTransactionFilter(String? type) async {
    _txTypeFilter = type;
    notifyListeners();
    try {
      _transactions = await _portfolioService.listAllMyTransactions(type: type);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clear() {
    _portfolios = [];
    _selectedPortfolioId = null;
    _stats = null;
    _transactions = [];
    _error = null;
    notifyListeners();
  }
}

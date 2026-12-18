import '../models/portfolio_model.dart';
import '../models/transaction_model.dart';
import 'api_client.dart';

class PortfolioService {
  final ApiClient _client;

  PortfolioService(this._client);

  Future<List<PortfolioModel>> listPortfolios() async {
    final list = await _client.get('/api/portfolios') as List<dynamic>;
    return list.map((e) => PortfolioModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PortfolioModel> getPortfolio(int id) async {
    final data = await _client.get('/api/portfolios/$id') as Map<String, dynamic>;
    return PortfolioModel.fromJson(data);
  }

  Future<PortfolioModel> createPortfolio({
    required String name,
    String? description,
    double initialBalance = 10000.0,
  }) async {
    final data = await _client.post(
      '/api/portfolios',
      body: {
        'name': name,
        'description': description,
        'initialBalance': initialBalance,
      },
    ) as Map<String, dynamic>;
    return PortfolioModel.fromJson(data);
  }

  Future<PortfolioModel> updatePortfolio(int id, {required String name, String? description}) async {
    final data = await _client.put(
      '/api/portfolios/$id',
      body: {'name': name, 'description': description},
    ) as Map<String, dynamic>;
    return PortfolioModel.fromJson(data);
  }

  Future<void> deletePortfolio(int id) async {
    await _client.delete('/api/portfolios/$id');
  }

  Future<PortfolioModel> resetPortfolio(int id) async {
    final data = await _client.post('/api/portfolios/$id/reset') as Map<String, dynamic>;
    return PortfolioModel.fromJson(data);
  }

  Future<TransactionModel> executeTrade({
    required int portfolioId,
    required int cryptoId,
    required String type,
    required double quantity,
    String? note,
  }) async {
    final data = await _client.post(
      '/api/portfolios/$portfolioId/transactions',
      body: {
        'cryptoId': cryptoId,
        'type': type,
        'quantity': quantity,
        'note': note,
      },
    ) as Map<String, dynamic>;
    return TransactionModel.fromJson(data);
  }

  Future<List<TransactionModel>> listPortfolioTransactions(int portfolioId, {String? type}) async {
    final query = type != null ? {'type': type} : null;
    final list = await _client.get('/api/portfolios/$portfolioId/transactions', query: query) as List<dynamic>;
    return list.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<TransactionModel>> listAllMyTransactions({String? type}) async {
    final query = type != null ? {'type': type} : null;
    final list = await _client.get('/api/transactions', query: query) as List<dynamic>;
    return list.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PortfolioStatsModel> getStats(int portfolioId) async {
    final data = await _client.get('/api/portfolios/$portfolioId/stats') as Map<String, dynamic>;
    return PortfolioStatsModel.fromJson(data);
  }
}

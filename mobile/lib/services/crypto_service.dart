import '../models/crypto_model.dart';
import 'api_client.dart';

class CryptoService {
  final ApiClient _client;

  CryptoService(this._client);

  Future<List<CryptoModel>> listCryptos({String? search}) async {
    final query = (search != null && search.trim().isNotEmpty)
        ? {'search': search.trim()}
        : null;
    final list = await _client.get('/api/cryptos', query: query) as List<dynamic>;
    return list.map((e) => CryptoModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CryptoModel> getCryptoDetail(int id) async {
    final data = await _client.get('/api/cryptos/$id') as Map<String, dynamic>;
    return CryptoModel.fromJson(data);
  }

  Future<CryptoChartModel> getCryptoChart(int id, {int days = 7}) async {
    final data = await _client.get('/api/cryptos/$id/chart', query: {'days': '$days'}) as Map<String, dynamic>;
    return CryptoChartModel.fromJson(data);
  }

  Future<void> refreshPrices() async {
    await _client.post('/api/cryptos/refresh');
  }

  Future<List<CryptoModel>> listFavorites() async {
    final list = await _client.get('/api/favorites') as List<dynamic>;
    return list.map((e) => CryptoModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CryptoModel> addFavorite(int cryptoId) async {
    final data = await _client.post('/api/favorites/$cryptoId') as Map<String, dynamic>;
    return CryptoModel.fromJson(data);
  }

  Future<void> removeFavorite(int cryptoId) async {
    await _client.delete('/api/favorites/$cryptoId');
  }
}

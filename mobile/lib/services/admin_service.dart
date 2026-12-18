import '../models/admin_model.dart';
import '../models/crypto_model.dart';
import 'api_client.dart';

class AdminService {
  final ApiClient _client;

  AdminService(this._client);

  Future<AdminStatsModel> getStats() async {
    final data = await _client.get('/api/admin/stats') as Map<String, dynamic>;
    return AdminStatsModel.fromJson(data);
  }

  Future<List<AdminUserModel>> listUsers() async {
    final list = await _client.get('/api/admin/users') as List<dynamic>;
    return list.map((e) => AdminUserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<AdminUserModel> updateUserStatus(int userId, bool enabled) async {
    final data = await _client.patch(
      '/api/admin/users/$userId/status',
      body: {'enabled': enabled},
    ) as Map<String, dynamic>;
    return AdminUserModel.fromJson(data);
  }

  Future<AdminUserModel> updateUserRole(int userId, String role) async {
    final data = await _client.patch(
      '/api/admin/users/$userId/role',
      body: {'role': role},
    ) as Map<String, dynamic>;
    return AdminUserModel.fromJson(data);
  }

  Future<List<CryptoModel>> listAllCryptos() async {
    final list = await _client.get('/api/admin/cryptos') as List<dynamic>;
    return list.map((e) => CryptoModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CryptoModel> createCrypto({
    required String coingeckoId,
    required String symbol,
    required String name,
    String? imageUrl,
    double? currentPrice,
    int? marketCapRank,
    bool active = true,
  }) async {
    final data = await _client.post(
      '/api/admin/cryptos',
      body: {
        'coingeckoId': coingeckoId,
        'symbol': symbol,
        'name': name,
        'imageUrl': imageUrl,
        'currentPrice': currentPrice,
        'marketCapRank': marketCapRank,
        'active': active,
      },
    ) as Map<String, dynamic>;
    return CryptoModel.fromJson(data);
  }

  Future<CryptoModel> updateCrypto(
    int id, {
    required String coingeckoId,
    required String symbol,
    required String name,
    String? imageUrl,
    double? currentPrice,
    int? marketCapRank,
    bool active = true,
  }) async {
    final data = await _client.put(
      '/api/admin/cryptos/$id',
      body: {
        'coingeckoId': coingeckoId,
        'symbol': symbol,
        'name': name,
        'imageUrl': imageUrl,
        'currentPrice': currentPrice,
        'marketCapRank': marketCapRank,
        'active': active,
      },
    ) as Map<String, dynamic>;
    return CryptoModel.fromJson(data);
  }

  Future<void> deleteCrypto(int id) async {
    await _client.delete('/api/admin/cryptos/$id');
  }

  Future<int> syncMarketNow() async {
    final data = await _client.post('/api/admin/cryptos/sync') as Map<String, dynamic>;
    return (data['updated'] as num?)?.toInt() ?? 0;
  }
}

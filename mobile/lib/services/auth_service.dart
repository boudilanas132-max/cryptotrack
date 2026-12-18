import '../models/user_model.dart';
import 'api_client.dart';

class AuthResult {
  final String token;
  final UserModel user;

  const AuthResult({required this.token, required this.user});
}

class AuthService {
  final ApiClient _client;

  AuthService(this._client);

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
    String preferredCurrency = 'USD',
  }) async {
    final data = await _client.post(
      '/api/auth/register',
      authenticated: false,
      body: {
        'fullName': fullName,
        'email': email,
        'password': password,
        'preferredCurrency': preferredCurrency,
      },
    ) as Map<String, dynamic>;

    return AuthResult(
      token: data['token'] as String,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      '/api/auth/login',
      authenticated: false,
      body: {
        'email': email,
        'password': password,
      },
    ) as Map<String, dynamic>;

    return AuthResult(
      token: data['token'] as String,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<UserModel> getProfile() async {
    final data = await _client.get('/api/users/me') as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  Future<UserModel> updateProfile({
    required String fullName,
    String? avatarUrl,
    String preferredCurrency = 'USD',
  }) async {
    final data = await _client.put(
      '/api/users/me',
      body: {
        'fullName': fullName,
        'avatarUrl': avatarUrl,
        'preferredCurrency': preferredCurrency,
      },
    ) as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.put(
      '/api/users/me/password',
      body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}

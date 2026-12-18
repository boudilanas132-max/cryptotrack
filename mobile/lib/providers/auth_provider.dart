import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_config.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'cryptotrack_jwt_token';
  static const _serverUrlKey = 'cryptotrack_server_url';

  final ApiClient apiClient;
  late final AuthService _authService;

  UserModel? _user;
  bool _initialized = false;
  bool _isLoading = false;
  String? _error;

  AuthProvider({required this.apiClient}) {
    _authService = AuthService(apiClient);
  }

  UserModel? get user => _user;
  bool get isAuthenticated => _user != null && apiClient.token != null;
  bool get isInitialized => _initialized;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get serverUrl => apiClient.baseUrl;

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_serverUrlKey);
      if (savedUrl != null && savedUrl.isNotEmpty) {
        apiClient.updateBaseUrl(savedUrl);
      } else {
        apiClient.updateBaseUrl(ApiConfig.defaultBaseUrl());
      }

      final token = prefs.getString(_tokenKey);
      if (token != null && token.isNotEmpty) {
        apiClient.setToken(token);
        try {
          _user = await _authService.getProfile();
        } catch (_) {
          apiClient.setToken(null);
          await prefs.remove(_tokenKey);
          _user = null;
        }
      }
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> updateServerUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    apiClient.updateBaseUrl(trimmed);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverUrlKey, apiClient.baseUrl);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      final result = await _authService.login(email: email, password: password);
      await _persistSession(result.token, result.user);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String preferredCurrency = 'USD',
  }) async {
    _setLoading(true);
    _error = null;
    try {
      final result = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
        preferredCurrency: preferredCurrency,
      );
      await _persistSession(result.token, result.user);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? avatarUrl,
    String preferredCurrency = 'USD',
  }) async {
    _setLoading(true);
    _error = null;
    try {
      _user = await _authService.updateProfile(
        fullName: fullName,
        avatarUrl: avatarUrl,
        preferredCurrency: preferredCurrency,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _user = null;
    _error = null;
    apiClient.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    notifyListeners();
  }

  Future<void> _persistSession(String token, UserModel user) async {
    apiClient.setToken(token);
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

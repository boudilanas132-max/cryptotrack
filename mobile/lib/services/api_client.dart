import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiClient {
  String baseUrl;
  String? _token;

  ApiClient({required this.baseUrl});

  void setToken(String? token) {
    _token = token;
  }

  String? get token => _token;

  void updateBaseUrl(String newUrl) {
    baseUrl = newUrl.endsWith('/') ? newUrl.substring(0, newUrl.length - 1) : newUrl;
  }

  Map<String, String> _headers({bool authenticated = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (authenticated && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalized').replace(queryParameters: query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query, bool authenticated = true}) async {
    final response = await http
        .get(_uri(path, query), headers: _headers(authenticated: authenticated))
        .timeout(const Duration(seconds: 12));
    return _handleResponse(response);
  }

  Future<dynamic> post(String path, {Object? body, bool authenticated = true}) async {
    final response = await http
        .post(
          _uri(path),
          headers: _headers(authenticated: authenticated),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 12));
    return _handleResponse(response);
  }

  Future<dynamic> put(String path, {Object? body, bool authenticated = true}) async {
    final response = await http
        .put(
          _uri(path),
          headers: _headers(authenticated: authenticated),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 12));
    return _handleResponse(response);
  }

  Future<dynamic> patch(String path, {Object? body, bool authenticated = true}) async {
    final response = await http
        .patch(
          _uri(path),
          headers: _headers(authenticated: authenticated),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 12));
    return _handleResponse(response);
  }

  Future<void> delete(String path, {bool authenticated = true}) async {
    final response = await http
        .delete(_uri(path), headers: _headers(authenticated: authenticated))
        .timeout(const Duration(seconds: 12));
    _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }

    String errorMessage = 'Erreur HTTP ${response.statusCode}';
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        if (decoded['fieldErrors'] is Map) {
          final fields = (decoded['fieldErrors'] as Map).values.join('\n');
          if (fields.isNotEmpty) {
            errorMessage = fields;
          }
        } else if (decoded['message'] != null) {
          errorMessage = decoded['message'].toString();
        }
      }
    } catch (_) {}

    throw ApiException(response.statusCode, errorMessage);
  }
}

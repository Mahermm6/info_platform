import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient api;
  final _storage = const FlutterSecureStorage();
  static const _tokenKey = 'jwt';

  AuthService(this.api);

  Future<void> loadToken() async {
    final token = await _storage.read(key: _tokenKey);
    api.setToken(token);
  }

  Future<void> login(String email, String password) async {
    final res = await api.post('/api/auth/login', {'email': email, 'password': password});
    final token = res['token'] as String?;
    if (token == null) throw Exception('No token returned');
    await _storage.write(key: _tokenKey, value: token);
    api.setToken(token);
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    api.setToken(null);
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'env.dart';

class ApiClient {
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _headers({bool auth = false}) {
    final headers = {'Content-Type': 'application/json'};
    if (auth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String path, {bool auth = false}) async {
    final res = await http.get(Uri.parse('${Env.baseUrl}$path'), headers: _headers(auth: auth));
    return _handle(res);
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body, {bool auth = false}) async {
    final res = await http.post(Uri.parse('${Env.baseUrl}$path'),
        headers: _headers(auth: auth), body: jsonEncode(body));
    return _handle(res);
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body, {bool auth = false}) async {
    final res = await http.put(Uri.parse('${Env.baseUrl}$path'),
        headers: _headers(auth: auth), body: jsonEncode(body));
    return _handle(res);
  }

  Future<Map<String, dynamic>> delete(String path, {bool auth = false}) async {
    final res = await http.delete(Uri.parse('${Env.baseUrl}$path'), headers: _headers(auth: auth));
    return _handle(res);
  }

  Map<String, dynamic> _handle(http.Response res) {
    final isJson = res.headers['content-type']?.contains('application/json') ?? false;
    final body = isJson && res.body.isNotEmpty ? jsonDecode(res.body) : {'raw': res.body};
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body is Map<String, dynamic> ? body : {'data': body};
    }
    throw Exception(body is Map && body['error'] != null ? body['error'] : 'HTTP ${res.statusCode}');
  }
}

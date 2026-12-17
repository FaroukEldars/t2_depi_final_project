import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vendoraappv1/core/api_config.dart';

import '../models/login_response.dart';

class AuthService {
  Future<LoginResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/Auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final loginResponse = LoginResponse.fromJson(data);

        const storage = FlutterSecureStorage();
        await storage.write(key: 'token', value: loginResponse.token);
        await storage.write(key: 'role', value: loginResponse.role);

        return loginResponse;
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'فشل تسجيل الدخول');
      }
    } catch (e) {
      throw Exception('مشكلة في الاتصال: $e');
    }
  }

  Future<Map<String, String?>> getStoredSession() async {
    const storage = FlutterSecureStorage();
    final token = await storage.read(key: 'token');
    final role = await storage.read(key: 'role');
    return {'token': token, 'role': role};
  }

  Future<void> logout() async {
    const storage = FlutterSecureStorage();
    await storage.deleteAll();
  }
}

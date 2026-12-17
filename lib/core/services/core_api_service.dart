import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../features/auth/login_screen.dart';
import '../api_config.dart';

class CoreApiService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: 'token');
    if (token == null || token.isEmpty) {
      await _handleUnauthorized();
      throw Exception('انتهت جلسة تسجيل الدخول، يرجى تسجيل الدخول مجدداً');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String endpoint) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: headers,
    );
    return _processResponse(response);
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _processResponse(response);
  }

  Future<dynamic> delete(String endpoint) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'), // 👈 استخدمنا ApiConfig
      headers: headers,
    );
    return _processResponse(response);
  }

  Future<dynamic> _processResponse(http.Response response) async {
    if (response.statusCode == 401) {
      await _handleUnauthorized();
      throw Exception('انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    throw Exception(_extractErrorMessage(response.body, response.statusCode));
  }

  Future<void> _handleUnauthorized() async {
    await _storage.deleteAll();
    final nav = navigatorKey.currentState;
    if (nav != null) {
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  String _extractErrorMessage(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {}
    if (statusCode == 403) return 'ليس لديك صلاحية تنفيذ هذا الإجراء';
    if (statusCode == 404) return 'العنصر المطلوب غير موجود';
    return 'حدث خطأ في الاتصال بالسيرفر ($statusCode)';
  }

  Future<Map<String, String>> getCurrentUserFromToken() async {
    final token = await _storage.read(key: 'token');
    final storedRole = await _storage.read(key: 'role') ?? '';
    if (token == null || token.isEmpty) {
      return {'fullName': 'مستخدم', 'email': '', 'role': storedRole};
    }

    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return {'fullName': 'مستخدم', 'email': '', 'role': storedRole};
      }
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(payload) as Map<String, dynamic>;

      final fullName = map['FullName']?.toString() ?? 'مستخدم';
      final email = map['email']?.toString() ?? '';
      final role = storedRole.isNotEmpty
          ? storedRole
          : (map['http://schemas.microsoft.com/ws/2008/06/identity/claims/role']
                    ?.toString() ??
                '');

      return {'fullName': fullName, 'email': email, 'role': role};
    } catch (_) {
      return {'fullName': 'مستخدم', 'email': '', 'role': storedRole};
    }
  }
}

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vendoraappv1/features/auth/models/login_response.dart';
import 'package:vendoraappv1/features/auth/services/auth_service.dart';

import '../../helpers/test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => mockSecureStorage());

  group('LoginResponse.fromJson', () {
    test('بيقرأ token و role', () {
      final r = LoginResponse.fromJson({'token': 't', 'role': 'Admin'});
      expect(r.token, 't');
      expect(r.role, 'Admin');
    });

    test('القيم الناقصة → string فاضي', () {
      final r = LoginResponse.fromJson({});
      expect(r.token, '');
      expect(r.role, '');
    });
  });

  group('AuthService.login', () {
    test('نجاح: بيبعت الإيميل والباسورد وبيخزّن الـ token والـ role', () async {
      late http.Request captured;
      final client = MockClient((req) async {
        captured = req;
        return jsonResponse({'token': 'jwt-token', 'role': 'SalesEmployee'});
      });

      final result = await withMockClient(
        client,
        () => AuthService().login('user@vendora.com', 'secret1'),
      );

      expect(captured.method, 'POST');
      expect(captured.url.path, '/api/Auth/login');
      expect(jsonDecode(captured.body),
          {'email': 'user@vendora.com', 'password': 'secret1'});

      expect(result.role, 'SalesEmployee');
      const storage = FlutterSecureStorage();
      expect(await storage.read(key: 'token'), 'jwt-token');
      expect(await storage.read(key: 'role'), 'SalesEmployee');
    });

    test('فشل: بيرمي Exception فيها رسالة السيرفر ومش بيخزّن حاجة', () async {
      final client = MockClient(
        (_) async => jsonResponse({'message': 'بيانات الدخول غير صحيحة'}, 401),
      );

      await expectLater(
        withMockClient(client, () => AuthService().login('a@b.com', 'wrong12')),
        throwsA(predicate(
            (e) => e.toString().contains('بيانات الدخول غير صحيحة'))),
      );

      expect(await const FlutterSecureStorage().read(key: 'token'), isNull);
    });

    test('فشل من غير message → الرسالة الافتراضية', () async {
      final client = MockClient((_) async => jsonResponse({}, 400));

      await expectLater(
        withMockClient(client, () => AuthService().login('a@b.com', 'x123456')),
        throwsA(predicate((e) => e.toString().contains('فشل تسجيل الدخول'))),
      );
    });

    test('مشكلة شبكة → "مشكلة في الاتصال"', () async {
      final client = MockClient((_) async => throw http.ClientException('down'));

      await expectLater(
        withMockClient(client, () => AuthService().login('a@b.com', 'x123456')),
        throwsA(predicate((e) => e.toString().contains('مشكلة في الاتصال'))),
      );
    });
  });

  group('الجلسة', () {
    test('getStoredSession بترجّع القيم المخزّنة', () async {
      mockSecureStorage({'token': 'tt', 'role': 'Admin'});
      final session = await AuthService().getStoredSession();
      expect(session, {'token': 'tt', 'role': 'Admin'});
    });

    test('getStoredSession من غير جلسة → nulls', () async {
      final session = await AuthService().getStoredSession();
      expect(session['token'], isNull);
      expect(session['role'], isNull);
    });

    test('logout بيمسح كل حاجة', () async {
      mockSecureStorage({'token': 'tt', 'role': 'Admin'});
      await AuthService().logout();
      final session = await AuthService().getStoredSession();
      expect(session['token'], isNull);
      expect(session['role'], isNull);
    });
  });
}

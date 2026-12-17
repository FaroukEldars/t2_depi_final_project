import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vendoraappv1/core/services/core_api_service.dart';
import 'package:vendoraappv1/features/auth/login_screen.dart';

import '../../helpers/test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CoreApiService api;

  setUp(() {
    mockSecureStorage({'token': 'abc123', 'role': 'Admin'});
    api = CoreApiService();
  });

  group('الطلبات (GET / POST / DELETE)', () {
    test('GET بيبعت Bearer token وبيفك الـ JSON', () async {
      late http.Request captured;
      final client = MockClient((req) async {
        captured = req;
        return jsonResponse({'ok': true});
      });

      final result = await withMockClient(client, () => api.get('/Products'));

      expect(result, {'ok': true});
      expect(captured.method, 'GET');
      expect(captured.url.toString(),
          'https://vendoraerp.runasp.net/api/Products');
      expect(captured.headers['Authorization'], 'Bearer abc123');
      expect(captured.headers['Content-Type'], contains('application/json'));
    });

    test('POST بيبعت الـ body كـ JSON', () async {
      late http.Request captured;
      final client = MockClient((req) async {
        captured = req;
        return jsonResponse({'id': 7}, 201);
      });

      final result = await withMockClient(
        client,
        () => api.post('/Sales', {'paymentMethod': 'Cash'}),
      );

      expect(result, {'id': 7});
      expect(captured.method, 'POST');
      expect(captured.body, '{"paymentMethod":"Cash"}');
    });

    test('DELETE شغال', () async {
      late http.Request captured;
      final client = MockClient((req) async {
        captured = req;
        return http.Response('', 204);
      });

      final result =
          await withMockClient(client, () => api.delete('/Products/5'));

      expect(captured.method, 'DELETE');
      expect(captured.url.path, '/api/Products/5');
      expect(result, isNull);
    });

    test('الـ body الفاضي (200) بيرجّع null', () async {
      final client = MockClient((_) async => http.Response('', 200));
      expect(await withMockClient(client, () => api.get('/x')), isNull);
    });
  });

  group('معالجة الأخطاء', () {
    test('بيطلّع message من الـ API لو موجودة', () async {
      final client =
          MockClient((_) async => jsonResponse({'message': 'الكمية غير كافية'}, 400));
      expect(
        withMockClient(client, () => api.get('/x')),
        throwsA(predicate((e) => e.toString().contains('الكمية غير كافية'))),
      );
    });

    test('403 → رسالة الصلاحيات', () async {
      final client = MockClient((_) async => http.Response('nope', 403));
      expect(
        withMockClient(client, () => api.get('/x')),
        throwsA(predicate((e) => e.toString().contains('ليس لديك صلاحية'))),
      );
    });

    test('404 → رسالة غير موجود', () async {
      final client = MockClient((_) async => http.Response('', 404));
      expect(
        withMockClient(client, () => api.get('/x')),
        throwsA(predicate((e) => e.toString().contains('غير موجود'))),
      );
    });

    test('500 → رسالة عامة فيها كود الخطأ', () async {
      final client = MockClient((_) async => http.Response('boom', 500));
      expect(
        withMockClient(client, () => api.get('/x')),
        throwsA(predicate((e) => e.toString().contains('(500)'))),
      );
    });

    test('401 بيمسح الـ storage ويرمي Exception', () async {
      final client = MockClient((_) async => http.Response('', 401));

      await expectLater(
        withMockClient(client, () => api.get('/x')),
        throwsA(predicate((e) => e.toString().contains('انتهت صلاحية الجلسة'))),
      );

      const storage = FlutterSecureStorage();
      expect(await storage.read(key: 'token'), isNull);
      expect(await storage.read(key: 'role'), isNull);
    });

    test('من غير token مش بيبعت الطلب أصلاً', () async {
      mockSecureStorage();
      var called = false;
      final client = MockClient((_) async {
        called = true;
        return jsonResponse({});
      });

      await expectLater(
        withMockClient(client, () => api.get('/x')),
        throwsA(predicate((e) => e.toString().contains('انتهت جلسة'))),
      );
      expect(called, isFalse);
    });
  });

  testWidgets('401 بيوجّه المستخدم لشاشة تسجيل الدخول', (tester) async {
    usePhoneSize(tester);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapApp(
        const Scaffold(body: SizedBox.shrink()),
        navigatorKey: CoreApiService.navigatorKey,
      ),
    );

    final client = MockClient((_) async => http.Response('', 401));
    withMockClient(client, () => api.get('/x')).catchError((_) => null);

    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  group('getCurrentUserFromToken', () {
    test('بيقرأ الاسم والإيميل والصلاحية من الـ JWT', () async {
      mockSecureStorage({
        'token': fakeJwt({
          'FullName': 'أحمد علي',
          'email': 'ahmed@vendora.com',
          roleClaim: 'SalesEmployee',
        }),
      });

      final info = await CoreApiService().getCurrentUserFromToken();
      expect(info['fullName'], 'أحمد علي');
      expect(info['email'], 'ahmed@vendora.com');
      expect(info['role'], 'SalesEmployee');
    });

    test('الـ role المخزّنة ليها أولوية على اللي في الـ token', () async {
      mockSecureStorage({
        'token': fakeJwt({roleClaim: 'SalesEmployee'}),
        'role': 'Admin',
      });
      final info = await CoreApiService().getCurrentUserFromToken();
      expect(info['role'], 'Admin');
    });

    test('من غير token → قيم افتراضية', () async {
      mockSecureStorage({'role': 'Admin'});
      final info = await CoreApiService().getCurrentUserFromToken();
      expect(info['fullName'], 'مستخدم');
      expect(info['email'], '');
      expect(info['role'], 'Admin');
    });

    test('token بصيغة غلط → قيم افتراضية من غير كراش', () async {
      mockSecureStorage({'token': 'not-a-jwt'});
      final info = await CoreApiService().getCurrentUserFromToken();
      expect(info['fullName'], 'مستخدم');
    });

    test('payload مش JSON → قيم افتراضية من غير كراش', () async {
      mockSecureStorage({'token': 'a.@@@.c'});
      final info = await CoreApiService().getCurrentUserFromToken();
      expect(info['fullName'], 'مستخدم');
      expect(info['email'], '');
    });
  });
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/features/auth/login_screen.dart';
import 'package:vendoraappv1/features/roles/admin/pages/admin_dashboard.dart';
import 'package:vendoraappv1/features/roles/inventory/pages/inventory_dashboard.dart';
import 'package:vendoraappv1/features/roles/purchase/pages/purchase_dashboard.dart';
import 'package:vendoraappv1/features/roles/sales/pages/sales_dashboard.dart';

import '../../helpers/test_helpers.dart';

Finder get _emailField => find.byType(TextFormField).at(0);
Finder get _passwordField => find.byType(TextFormField).at(1);
Finder get _loginButton => find.byType(ElevatedButton);

Future<void> _pumpLogin(WidgetTester tester) async {
  usePhoneSize(tester);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(wrapApp(const LoginScreen()));
}

void main() {
  setUp(() => mockSecureStorage());

  group('شكل الشاشة', () {
    testWidgets('بتعرض العنوان والحقلين وزرار الدخول', (tester) async {
      await _pumpLogin(tester);

      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('اسم المستخدم أو البريد الإلكتروني'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
      expect(find.text('دخول'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(Image), findsOneWidget); // اللوجو
    });
  });

  group('التحقق من المدخلات (Validation)', () {
    testWidgets('الحقول فاضية → رسالتين', (tester) async {
      await _pumpLogin(tester);

      await tester.tap(_loginButton);
      await tester.pump();

      expect(find.text('يرجى إدخال اسم المستخدم'), findsOneWidget);
      expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);
    });

    testWidgets('كلمة المرور أقل من 6 أحرف', (tester) async {
      await _pumpLogin(tester);

      await tester.enterText(_emailField, 'user@vendora.com');
      await tester.enterText(_passwordField, '12345');
      await tester.tap(_loginButton);
      await tester.pump();

      expect(find.text('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
          findsOneWidget);
      expect(find.text('يرجى إدخال اسم المستخدم'), findsNothing);
    });

    testWidgets('مدخلات صحيحة → مفيش رسائل خطأ', (tester) async {
      await _pumpLogin(tester);
      final client = MockClient((_) async => jsonResponse({}, 400));

      await withMockClient(client, () async {
        await tester.enterText(_emailField, 'user@vendora.com');
        await tester.enterText(_passwordField, '123456');
        await tester.tap(_loginButton);
        await tester.pump();
      });

      expect(find.text('يرجى إدخال اسم المستخدم'), findsNothing);
      expect(find.text('يرجى إدخال كلمة المرور'), findsNothing);
      expect(find.text('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
          findsNothing);
    });
  });

  group('إظهار / إخفاء كلمة المرور', () {
    testWidgets('الأيقونة بتبدّل الحالة', (tester) async {
      await _pumpLogin(tester);

      bool obscured() =>
          tester.widget<TextField>(find.byType(TextField).at(1)).obscureText;

      expect(obscured(), isTrue);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      expect(obscured(), isFalse);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(obscured(), isTrue);
    });
  });

  group('تسجيل الدخول', () {
    testWidgets('وقت الانتظار: الزرار بيتعطّل وبيظهر spinner', (tester) async {
      await _pumpLogin(tester);
      final client = MockClient((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        return jsonResponse({'token': 't', 'role': 'Unknown'});
      });

      await withMockClient(client, () async {
        await tester.enterText(_emailField, 'user@vendora.com');
        await tester.enterText(_passwordField, '123456');
        await tester.tap(_loginButton);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(
          tester.widget<ElevatedButton>(_loginButton).onPressed,
          isNull,
        );

        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
      });
    });

    testWidgets('بيانات غلط → SnackBar برسالة السيرفر ويفضل في الشاشة',
        (tester) async {
      await _pumpLogin(tester);
      final client = MockClient(
        (_) async => jsonResponse({'message': 'بيانات الدخول غير صحيحة'}, 401),
      );

      await withMockClient(client, () async {
        await tester.enterText(_emailField, 'user@vendora.com');
        await tester.enterText(_passwordField, 'wrongpass');
        await tester.tap(_loginButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      });

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('بيانات الدخول غير صحيحة'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
      // الزرار رجع يشتغل
      expect(tester.widget<ElevatedButton>(_loginButton).onPressed, isNotNull);
    });

    testWidgets('صلاحية غير معروفة → SnackBar', (tester) async {
      await _pumpLogin(tester);
      final client =
          MockClient((_) async => jsonResponse({'token': 't', 'role': 'Hacker'}));

      await withMockClient(client, () async {
        await tester.enterText(_emailField, 'user@vendora.com');
        await tester.enterText(_passwordField, '123456');
        await tester.tap(_loginButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      });

      expect(find.text('صلاحية غير معروفة!'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('نجاح → بيخزّن الجلسة', (tester) async {
      await _pumpLogin(tester);
      final client = MockClient(
          (_) async => jsonResponse({'token': 'jwt', 'role': 'SalesEmployee'}));

      await withMockClient(client, () async {
        await tester.enterText(_emailField, 'user@vendora.com');
        await tester.enterText(_passwordField, '123456');
        await tester.tap(_loginButton);
        await tester.pumpAndSettle();
      });

      final stored = await tester.runAsync(
        () => const FlutterSecureStorage().read(key: 'token'),
      );
      expect(stored, 'jwt');
    });
  });

  group('التوجيه حسب الصلاحية', () {
    // الـ Admin بيعمل طلب dashboard-summary أول ما يفتح، فبنرد عليه برضه.
    final routes = <String, (Type, String)>{
      'Admin': (AdminDashboard, 'لوحة التحكم'),
      'InventoryManager': (InventoryDashboard, 'لوحة المخزون'),
      'PurchaseManager': (PurchaseDashboard, 'لوحة المشتريات'),
      'SalesEmployee': (SalesDashboard, 'لوحة المبيعات'),
    };

    routes.forEach((role, target) {
      testWidgets('$role → ${target.$2}', (tester) async {
        await _pumpLogin(tester);
        final client = MockClient((http.Request req) async {
          if (req.url.path.endsWith('/Auth/login')) {
            return jsonResponse({'token': 'jwt', 'role': role});
          }
          return jsonResponse(<String, dynamic>{});
        });

        await withMockClient(client, () async {
          await tester.enterText(_emailField, 'user@vendora.com');
          await tester.enterText(_passwordField, '123456');
          await tester.tap(_loginButton);
          await tester.pumpAndSettle();
        });

        expect(find.byType(LoginScreen), findsNothing);
        expect(find.byType(target.$1), findsOneWidget);
        expect(find.text(target.$2), findsOneWidget);
      });
    });
  });
}

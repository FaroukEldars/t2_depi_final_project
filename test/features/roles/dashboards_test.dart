import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/features/auth/login_screen.dart';
import 'package:vendoraappv1/features/roles/admin/pages/admin_dashboard.dart';
import 'package:vendoraappv1/features/roles/inventory/pages/inventory_dashboard.dart';
import 'package:vendoraappv1/features/roles/purchase/pages/purchase_dashboard.dart';
import 'package:vendoraappv1/features/roles/sales/pages/pos_screen.dart';
import 'package:vendoraappv1/features/roles/sales/pages/sales_dashboard.dart';
import 'package:vendoraappv1/features/roles/sales/pages/sales_history_screen.dart';
import 'package:vendoraappv1/features/roles/shared/widgets/welcome_user_card.dart';

import '../../helpers/test_helpers.dart';

/// أي طلب API بيرجّع قيمة فاضية مناسبة (الشاشات الداخلية بتحمّل بيانات أول ما تفتح).
final _emptyApi = MockClient((http.Request req) async {
  final path = req.url.path;
  if (path.contains('/Reports/dashboard-summary')) {
    return jsonResponse(<String, dynamic>{});
  }
  if (req.url.queryParameters.containsKey('pageNumber')) {
    return jsonResponse({'totalCount': 0, 'data': []});
  }
  return jsonResponse([]);
});

Future<void> _pump(WidgetTester tester, Widget screen) async {
  usePhoneSize(tester);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(wrapApp(screen));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => mockSecureStorage({'token': 'tok', 'role': 'SalesEmployee'}));

  group('SalesDashboard', () {
    testWidgets('بيعرض العنوان وكارت الترحيب والأقسام', (tester) async {
      await _pump(tester, const SalesDashboard(userEmail: 'sales@vendora.com'));

      expect(find.text('لوحة المبيعات'), findsOneWidget);
      expect(find.byType(WelcomeUserCard), findsOneWidget);
      expect(find.text('أقسام المبيعات'), findsOneWidget);
      expect(find.text('نقطة البيع'), findsOneWidget);
      expect(find.text('سجل المبيعات'), findsOneWidget);
    });

    testWidgets('نقطة البيع بتفتح PosScreen', (tester) async {
      await _pump(tester, const SalesDashboard(userEmail: 'sales@vendora.com'));

      await withMockClient(_emptyApi, () async {
        await tester.tap(find.text('نقطة البيع'));
        await tester.pumpAndSettle();
      });

      expect(find.byType(PosScreen), findsOneWidget);
    });

    testWidgets('سجل المبيعات بيفتح SalesHistoryScreen', (tester) async {
      await _pump(tester, const SalesDashboard(userEmail: 'sales@vendora.com'));

      await withMockClient(_emptyApi, () async {
        await tester.tap(find.text('سجل المبيعات'));
        await tester.pumpAndSettle();
      });

      expect(find.byType(SalesHistoryScreen), findsOneWidget);
    });

    testWidgets('تسجيل الخروج بيمسح الجلسة ويرجّع لشاشة الدخول',
        (tester) async {
      await _pump(tester, const SalesDashboard(userEmail: 'sales@vendora.com'));

      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SalesDashboard), findsNothing);

      final token = await tester.runAsync(
        () => const FlutterSecureStorage().read(key: 'token'),
      );
      expect(token, isNull);
    });
  });

  group('InventoryDashboard', () {
    testWidgets('بيعرض العنوان وكارت الترحيب', (tester) async {
      await _pump(
          tester, const InventoryDashboard(userEmail: 'inv@vendora.com'));

      expect(find.text('لوحة المخزون'), findsOneWidget);
      expect(find.byType(WelcomeUserCard), findsOneWidget);
    });

    testWidgets('تسجيل الخروج', (tester) async {
      await _pump(
          tester, const InventoryDashboard(userEmail: 'inv@vendora.com'));

      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('PurchaseDashboard', () {
    testWidgets('بيعرض العنوان والأقسام', (tester) async {
      await _pump(
          tester, const PurchaseDashboard(userEmail: 'buy@vendora.com'));

      expect(find.text('لوحة المشتريات'), findsOneWidget);
      expect(find.text('أقسام المشتريات'), findsOneWidget);
      expect(find.byType(WelcomeUserCard), findsOneWidget);
    });

    testWidgets('تسجيل الخروج', (tester) async {
      await _pump(
          tester, const PurchaseDashboard(userEmail: 'buy@vendora.com'));

      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('AdminDashboard', () {
    testWidgets('بيعرض الأرقام من الـ API', (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      final client = MockClient((_) async => jsonResponse({
            'totalSalesToday': 1500,
            'totalSalesThisMonth': 42000,
            'totalInventoryValue': 90000,
            'lowStockCount': 7,
          }));

      await withMockClient(client, () async {
        await tester.pumpWidget(
          wrapApp(const AdminDashboard(userEmail: 'admin@vendora.com')),
        );
        await tester.pumpAndSettle();
      });

      expect(find.text('لوحة التحكم'), findsOneWidget);
      expect(find.text('7'), findsWidgets); // عدد النواقص
    });

    testWidgets('فشل الـ API → SnackBar بالرسالة ومفيش كراش', (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      final client = MockClient(
        (_) async => jsonResponse({'message': 'خطأ في الخادم'}, 500),
      );

      await withMockClient(client, () async {
        await tester.pumpWidget(
          wrapApp(const AdminDashboard(userEmail: 'admin@vendora.com')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      });

      expect(find.text('خطأ في الخادم'), findsOneWidget);
      expect(find.text('لوحة التحكم'), findsOneWidget);
    });
  });
}

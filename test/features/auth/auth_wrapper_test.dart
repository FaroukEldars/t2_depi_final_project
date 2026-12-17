import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/features/auth/auth_wrapper.dart';
import 'package:vendoraappv1/features/auth/login_screen.dart';
import 'package:vendoraappv1/features/roles/admin/pages/admin_dashboard.dart';
import 'package:vendoraappv1/features/roles/inventory/pages/inventory_dashboard.dart';
import 'package:vendoraappv1/features/roles/purchase/pages/purchase_dashboard.dart';
import 'package:vendoraappv1/features/roles/sales/pages/sales_dashboard.dart';

import '../../helpers/test_helpers.dart';

Future<void> _pumpWrapper(WidgetTester tester) async {
  usePhoneSize(tester);
  addTearDown(tester.view.reset);
  final client = MockClient((_) async => jsonResponse(<String, dynamic>{}));
  await withMockClient(client, () async {
    await tester.pumpWidget(wrapApp(const AuthWrapper()));
    await tester.pumpAndSettle();
  });
}

void main() {
  testWidgets('أول فريم: spinner أثناء فحص الجلسة', (tester) async {
    mockSecureStorage();
    await tester.pumpWidget(wrapApp(const AuthWrapper()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('من غير جلسة → شاشة الدخول', (tester) async {
    mockSecureStorage();
    await _pumpWrapper(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('role من غير token → شاشة الدخول', (tester) async {
    mockSecureStorage({'role': 'Admin'});
    await _pumpWrapper(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('token بصلاحية غير معروفة → شاشة الدخول', (tester) async {
    mockSecureStorage({'token': 't', 'role': 'Hacker'});
    await _pumpWrapper(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  final cases = <String, Type>{
    'Admin': AdminDashboard,
    'InventoryManager': InventoryDashboard,
    'PurchaseManager': PurchaseDashboard,
    'SalesEmployee': SalesDashboard,
  };

  cases.forEach((role, screen) {
    testWidgets('$role → $screen', (tester) async {
      mockSecureStorage({'token': 't', 'role': role});
      await _pumpWrapper(tester);

      expect(find.byType(screen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });
  });
}

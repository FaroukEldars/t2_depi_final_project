import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/features/roles/shared/pages/profile_settings_screen.dart';
import 'package:vendoraappv1/features/roles/shared/widgets/welcome_user_card.dart';

import '../../helpers/test_helpers.dart';

Future<void> _pumpCard(WidgetTester tester,
    {String email = 'ahmed@vendora.com'}) async {
  usePhoneSize(tester);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    wrapApp(Scaffold(body: Center(child: WelcomeUserCard(userEmail: email)))),
  );
}

void main() {
  group('WelcomeUserCard', () {
    testWidgets('قبل ما البيانات تتحمّل بيعرض الإيميل مكان الاسم',
        (tester) async {
      mockSecureStorage();
      await _pumpCard(tester); // فريم واحد بس

      // مرة كاسم احتياطي ومرة في سطر الإيميل
      expect(find.text('ahmed@vendora.com'), findsNWidgets(2));
      expect(find.text('مرحباً،'), findsOneWidget);
    });

    testWidgets('من غير token بيعرض "مستخدم" وأول حرف كأفاتار', (tester) async {
      mockSecureStorage();
      await _pumpCard(tester);
      await tester.pumpAndSettle();

      expect(find.text('مستخدم'), findsOneWidget);
      expect(find.text('م'), findsOneWidget); // الحرف الأول
      expect(find.text('ahmed@vendora.com'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('بيعرض الاسم من الـ JWT وشارة الصلاحية بالعربي',
        (tester) async {
      mockSecureStorage({
        'token': fakeJwt({'FullName': 'أحمد علي', 'email': 'a@b.com'}),
        'role': 'SalesEmployee',
      });
      await _pumpCard(tester);
      await tester.pumpAndSettle();

      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text('موظف المبيعات'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget); // صورة الدور
    });

    for (final entry in {
      'Admin': 'مدير النظام',
      'InventoryManager': 'مدير المخزون',
      'PurchaseManager': 'مدير المشتريات',
      'SalesEmployee': 'موظف المبيعات',
    }.entries) {
      testWidgets('${entry.key} → ${entry.value}', (tester) async {
        mockSecureStorage({
          'token': fakeJwt({'FullName': 'Test User'}),
          'role': entry.key,
        });
        await _pumpCard(tester);
        await tester.pumpAndSettle();

        expect(find.text(entry.value), findsOneWidget);
      });
    }

    testWidgets('صلاحية غير معروفة بتتعرض كما هي ومعاها حرف كأفاتار',
        (tester) async {
      mockSecureStorage({
        'token': fakeJwt({'FullName': 'sara'}),
        'role': 'Guest',
      });
      await _pumpCard(tester);
      await tester.pumpAndSettle();

      expect(find.text('Guest'), findsOneWidget);
      expect(find.text('S'), findsOneWidget); // الحرف الأول بيتحوّل Uppercase
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('الضغط على الكارت بيفتح شاشة الإعدادات', (tester) async {
      mockSecureStorage({'token': fakeJwt({'FullName': 'أحمد'}), 'role': 'Admin'});
      await _pumpCard(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(WelcomeUserCard));
      await tester.pumpAndSettle();

      expect(find.byType(ProfileSettingsScreen), findsOneWidget);
    });
  });
}

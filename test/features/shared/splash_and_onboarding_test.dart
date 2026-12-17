import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendoraappv1/features/auth/login_screen.dart';
import 'package:vendoraappv1/features/onboarding/onboarding.dart';
import 'package:vendoraappv1/features/roles/sales/pages/sales_dashboard.dart';
import 'package:vendoraappv1/features/splash/splash_screen.dart';

import '../../helpers/test_helpers.dart';

/// بيعدّي وقت السبلاش (7 ثواني) وبعدها بيدي فرصة للـ async يخلص.
Future<void> _waitForSplash(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 8));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('SplashScreen', () {
    testWidgets('أول مرة يفتح التطبيق → Onboarding', (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      mockSecureStorage();

      await tester.pumpWidget(wrapApp(const SplashScreen()));
      expect(find.byType(SplashScreen), findsOneWidget);

      await _waitForSplash(tester);

      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('شاف الـ Onboarding ومفيش جلسة → Login', (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
      mockSecureStorage();

      await tester.pumpWidget(wrapApp(const SplashScreen()));
      await _waitForSplash(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('جلسة صالحة (SalesEmployee) → لوحة المبيعات', (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
      mockSecureStorage({'token': 't', 'role': 'SalesEmployee'});

      await tester.pumpWidget(wrapApp(const SplashScreen()));
      await _waitForSplash(tester);

      expect(find.byType(SalesDashboard), findsOneWidget);
    });

    testWidgets('جلسة بصلاحية غير معروفة → Login', (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
      mockSecureStorage({'token': 't', 'role': 'Hacker'});

      await tester.pumpWidget(wrapApp(const SplashScreen()));
      await _waitForSplash(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('الخروج من الشاشة قبل انتهاء المؤقت ما بيعملش كراش',
        (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      mockSecureStorage();

      await tester.pumpWidget(wrapApp(const SplashScreen()));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(wrapApp(const SizedBox())); // dispose

      await tester.pump(const Duration(seconds: 10));
      expect(tester.takeException(), isNull);
    });
  });

  group('OnboardingScreen', () {
    testWidgets('"تخطي" بيحفظ hasSeenOnboarding وبيفتح Login', (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      mockSecureStorage();

      await tester.pumpWidget(wrapApp(const OnboardingScreen()));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('تخطي'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(LoginScreen), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('hasSeenOnboarding'), isTrue);
    });

    testWidgets('زرار "التالي" بيقلّب الصفحات وآخر صفحة فيها "ابدأ الآن"',
        (tester) async {
      usePhoneSize(tester);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      mockSecureStorage();

      await tester.pumpWidget(wrapApp(const OnboardingScreen()));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('التالي'), findsOneWidget);
      expect(find.text('ابدأ الآن'), findsNothing);

      // الشاشة فيها 3 صفحات على الأقل (حسب القائمة في الكود)
      for (var i = 0; i < 3 && find.text('التالي').evaluate().isNotEmpty; i++) {
        await tester.tap(find.text('التالي'));
        await tester.pump(const Duration(milliseconds: 600));
      }

      expect(find.text('ابدأ الآن'), findsOneWidget);
    });
  });
}

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/core/theme/app_theme.dart';

/// يلفّ أي Widget بنفس إعدادات MaterialApp الموجودة في main.dart
/// (ثيم + عربي + RTL) عشان التيستات تشوف نفس الشكل الحقيقي.
Widget wrapApp(Widget child, {GlobalKey<NavigatorState>? navigatorKey}) {
  return MaterialApp(
    navigatorKey: navigatorKey,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('ar', 'AE')],
    locale: const Locale('ar', 'AE'),
    home: child,
  );
}

/// بيعمل JWT وهمي (الـ signature مش مهم لأن التطبيق بيقرأ الـ payload بس).
String fakeJwt(Map<String, dynamic> payload) {
  String enc(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${enc({'alg': 'none', 'typ': 'JWT'})}.${enc(payload)}.sig';
}

const roleClaim =
    'http://schemas.microsoft.com/ws/2008/06/identity/claims/role';

/// بيحط قيم جاهزة في FlutterSecureStorage المزيّف.
void mockSecureStorage([Map<String, String> values = const {}]) {
  FlutterSecureStorage.setMockInitialValues(Map<String, String>.of(values));
}

/// بيشغّل [body] وكل طلبات http جواه بتروح للـ [client] المزيّف
/// (من غير ما نغيّر أي كود في التطبيق).
Future<T> withMockClient<T>(MockClient client, Future<T> Function() body) {
  return http.runWithClient(body, () => client);
}

http.Response jsonResponse(Object? body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// حجم شاشة موبايل عشان ما يحصلش Overflow وهمي في الـ layout.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
}

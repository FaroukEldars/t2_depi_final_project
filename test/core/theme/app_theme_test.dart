import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/core/theme/app_colors.dart';
import 'package:vendoraappv1/core/theme/app_theme.dart';
import 'package:vendoraappv1/core/theme/theme_controller.dart';
import 'package:vendoraappv1/core/theme/theme_scope.dart';

void main() {
  group('AppTheme.lightTheme', () {
    final theme = AppTheme.lightTheme;

    test('إعدادات أساسية', () {
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);
    });

    test('الألوان من AppColors', () {
      expect(theme.colorScheme.primary, AppColors.brandBlue);
      expect(theme.colorScheme.secondary, AppColors.primary);
      expect(theme.colorScheme.tertiary, AppColors.brandOrange);
      expect(theme.colorScheme.outline, AppColors.border);
    });

    test('الـ AppBar بدون ظل وبخلفية بيضاء', () {
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.backgroundColor, AppColors.lightBackground);
    });

    test('خط Cairo متطبّق على الـ textTheme', () {
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Cairo');
      expect(theme.textTheme.bodyLarge?.color, AppColors.primaryText);
      expect(theme.textTheme.bodyMedium?.color, AppColors.secondaryText);
    });
  });

  group('ThemeController / ThemeScope', () {
    test('الوضع ثابت Light', () {
      final c = ThemeController();
      expect(c.mode, ThemeMode.light);
    });

    testWidgets('ThemeScope.of بترجّع الـ controller', (tester) async {
      final controller = ThemeController();
      late ThemeController found;
      late bool dark;

      await tester.pumpWidget(
        ThemeScope(
          controller: controller,
          child: Builder(builder: (context) {
            found = ThemeScope.of(context);
            dark = found.isDark(context);
            return const SizedBox();
          }),
        ),
      );

      expect(found, same(controller));
      expect(dark, isFalse);
    });
  });
}

import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
          primary: AppColors.brandBlue,
          secondary: AppColors.primary,
          tertiary: AppColors.brandOrange,
          surface: AppColors.lightBackground,
          onPrimary: AppColors.onPrimary,
          onSurface: AppColors.primaryText,
          outline: AppColors.border,
          surfaceContainerHighest: AppColors.inputBg,
        ),
        scaffoldBackgroundColor: AppColors.lightBackground,
        cardColor: AppColors.lightBackground,
        dividerColor: AppColors.border,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.lightBackground,
          foregroundColor: AppColors.lightText,
          elevation: 0,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.primaryText),
          bodyMedium: TextStyle(color: AppColors.secondaryText),
          bodySmall: TextStyle(color: AppColors.mutedText),
          titleLarge: TextStyle(color: AppColors.primaryText),
          titleSmall: TextStyle(color: AppColors.primaryText),
        ),
      );
}

import 'package:material_ui/material_ui.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode get mode => ThemeMode.light;

  bool isDark(BuildContext context) => false;
}

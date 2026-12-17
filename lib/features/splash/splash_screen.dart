import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vendoraappv1/features/auth/login_screen.dart';
import 'package:vendoraappv1/core/theme/app_colors.dart';
import 'package:vendoraappv1/features/onboarding/onboarding.dart';
import 'package:vendoraappv1/features/roles/admin/pages/admin_dashboard.dart';
import 'package:vendoraappv1/features/roles/inventory/pages/inventory_dashboard.dart';
import 'package:vendoraappv1/features/roles/purchase/pages/purchase_dashboard.dart';
import 'package:vendoraappv1/features/roles/sales/pages/sales_dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  late Animation<double> partsAnimation;
  late Animation<double> vendoraAnimation;
  late Animation<double> erpAnimation;

  Timer? navigationTimer;

  static const double logoWidth = 170;
  static const double logoHeight = logoWidth * 370 / 567;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );

    partsAnimation = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeInOutCubic),
    );

    vendoraAnimation = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.62, 0.82, curve: Curves.easeIn),
    );

    erpAnimation = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.84, 1.0, curve: Curves.easeIn),
    );

    controller.forward();

    navigationTimer = Timer(const Duration(seconds: 7), () async {
      if (!mounted) return;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

      if (!mounted) return;

      if (!hasSeenOnboarding) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        );
        return;
      }

      const storage = FlutterSecureStorage();
      final token = await storage.read(key: 'token');
      final role = await storage.read(key: 'role');

      if (!mounted) return;

      if (token != null && role != null) {
        if (role == 'Admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminDashboard(userEmail: "Admin"),
            ),
          );
        } else if (role == 'InventoryManager') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const InventoryDashboard(userEmail: "Inventory"),
            ),
          );
        } else if (role == 'PurchaseManager') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const PurchaseDashboard(userEmail: "Purchase"),
            ),
          );
        } else if (role == 'SalesEmployee') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const SalesDashboard(userEmail: "Sales"),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    navigationTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color brandColor = theme.colorScheme.secondary;
    final Color bgColor = theme.scaffoldBackgroundColor;
    final Color vendoraTextColor =
        theme.appBarTheme.foregroundColor ?? AppColors.lightText;
    final Color vendoraShadow = AppColors.lightShadow;

    final double startDistance =
        MediaQuery.of(context).size.width / 2 + logoWidth;

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: logoWidth,
              height: logoHeight,
              child: AnimatedBuilder(
                animation: partsAnimation,
                builder: (context, _) {
                  final double dx = (1 - partsAnimation.value) * startDistance;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: Transform.translate(
                          offset: Offset(-dx, 0),
                          child: Image.asset(
                            'assets/images/splash/v_blue.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Transform.translate(
                          offset: Offset(dx, 0),
                          child: Image.asset(
                            'assets/images/splash/v_red.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            FadeTransition(
              opacity: vendoraAnimation,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    'VENDORA',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 1.5
                        ..color = brandColor,
                    ),
                  ),
                  Text(
                    'VENDORA',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: vendoraTextColor,
                      shadows: [
                        Shadow(
                          color: brandColor,
                          blurRadius: 12,
                          offset: const Offset(0, 0),
                        ),
                        Shadow(
                          color: vendoraShadow,
                          blurRadius: 5,
                          offset: const Offset(2, 3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            FadeTransition(
              opacity: erpAnimation,
              child: Text(
                'ERP SYSTEM',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: brandColor,
                  letterSpacing: 6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../roles/admin/pages/admin_dashboard.dart';
import '../roles/inventory/pages/inventory_dashboard.dart';
import '../roles/purchase/pages/purchase_dashboard.dart';
import '../roles/sales/pages/sales_dashboard.dart';
import 'services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await _authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      final email = _emailController.text.trim();

      if (result.role == 'Admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AdminDashboard(userEmail: email),
          ),
        );
      } else if (result.role == 'InventoryManager') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => InventoryDashboard(userEmail: email),
          ),
        );
      } else if (result.role == 'PurchaseManager') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PurchaseDashboard(userEmail: email),
          ),
        );
      } else if (result.role == 'SalesEmployee') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SalesDashboard(userEmail: email),
          ),
        );
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('صلاحية غير معروفة!')));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scale = size.width / 375;

    final theme = Theme.of(context);
    final Color brandBlue = theme.colorScheme.primary;
    final Color primaryText =
        theme.textTheme.bodyLarge?.color ?? AppColors.primaryText;
    final Color secondaryText =
        theme.textTheme.bodyMedium?.color ?? AppColors.secondaryText;
    final Color inputBg = theme.colorScheme.surfaceContainerHighest;
    final Color borderColor = theme.colorScheme.outline;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: 24 * scale,
              vertical: 20 * scale,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/Logo.png',
                      width: 300 * scale,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: 40 * scale),
                  Text(
                    'تسجيل الدخول',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24 * scale,
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                  SizedBox(height: 30 * scale),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: primaryText, fontSize: 15 * scale),
                    decoration: InputDecoration(
                      hintText: 'اسم المستخدم أو البريد الإلكتروني',
                      hintStyle: TextStyle(
                        color: secondaryText.withValues(alpha: 0.5),
                        fontSize: 14 * scale,
                      ),
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        color: secondaryText,
                        size: 22 * scale,
                      ),
                      filled: true,
                      fillColor: inputBg,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 18 * scale,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14 * scale),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14 * scale),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14 * scale),
                        borderSide: BorderSide(color: brandBlue, width: 1.5),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال اسم المستخدم';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16 * scale),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: TextStyle(color: primaryText, fontSize: 15 * scale),
                    decoration: InputDecoration(
                      hintText: 'كلمة المرور',
                      hintStyle: TextStyle(
                        color: secondaryText.withValues(alpha: 0.5),
                        fontSize: 14 * scale,
                      ),
                      prefixIcon: Icon(
                        Icons.lock_outline_rounded,
                        color: secondaryText,
                        size: 22 * scale,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: secondaryText,
                          size: 22 * scale,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                      filled: true,
                      fillColor: inputBg,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 18 * scale,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14 * scale),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14 * scale),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14 * scale),
                        borderSide: BorderSide(color: brandBlue, width: 1.5),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور';
                      }
                      if (value.length < 6) {
                        return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 30 * scale),
                  SizedBox(
                    height: 56 * scale,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandBlue,
                        foregroundColor: theme.colorScheme.onPrimary,
                        elevation: 4,
                        shadowColor: brandBlue.withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16 * scale),
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: 24 * scale,
                              height: 24 * scale,
                              child: CircularProgressIndicator(
                                color: theme.colorScheme.onPrimary,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'دخول',
                                  style: TextStyle(
                                    fontSize: 18 * scale,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8 * scale),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 45 * scale),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

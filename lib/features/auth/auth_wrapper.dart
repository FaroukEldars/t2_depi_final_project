import 'package:material_ui/material_ui.dart';

import '../roles/admin/pages/admin_dashboard.dart';
import '../roles/inventory/pages/inventory_dashboard.dart';
import '../roles/purchase/pages/purchase_dashboard.dart';
import '../roles/sales/pages/sales_dashboard.dart';
import 'login_screen.dart';
import 'services/auth_service.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final _authService = AuthService();
  bool _isLoading = true;
  String? _role;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final session = await _authService.getStoredSession();

    if (!mounted) return;
    setState(() {
      _role = session['token'] != null ? session['role'] : null;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_role == null) {
      return const LoginScreen();
    }

    if (_role == 'Admin') {
      return const AdminDashboard(userEmail: "Admin");
    } else if (_role == 'InventoryManager') {
      return const InventoryDashboard(userEmail: "Inventory Manager");
    } else if (_role == 'PurchaseManager') {
      return const PurchaseDashboard(userEmail: "Purchase Manager");
    } else if (_role == 'SalesEmployee') {
      return const SalesDashboard(userEmail: "Sales Employee");
    }

    return const LoginScreen();
  }
}

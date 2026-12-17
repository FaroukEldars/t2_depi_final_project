import 'package:material_ui/material_ui.dart';

import '../../../auth/login_screen.dart';
import '../../../auth/services/auth_service.dart';
import '../../inventory/pages/categories_screen.dart';
import '../../inventory/pages/inventory_report_screen.dart';
import '../../inventory/pages/products_screen.dart';
import '../../purchase/pages/make_purchase_screen.dart';
import '../../purchase/pages/purchases_list_screen.dart';
import '../../purchase/pages/suppliers_screen.dart';
import '../../sales/pages/pos_screen.dart';
import '../../sales/pages/sales_history_screen.dart';
import '../../shared/widgets/welcome_user_card.dart';
import '../services/reports_service.dart';
import 'low_stock_screen.dart';
import 'users_screen.dart';

class AdminDashboard extends StatefulWidget {
  final String userEmail;
  const AdminDashboard({super.key, required this.userEmail});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ReportsService _reportsService = ReportsService();

  Map<String, dynamic>? _summary;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() => _isLoading = true);
    try {
      final data = await _reportsService.getDashboardSummary();
      if (!mounted) return;
      setState(() {
        _summary = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final salesToday =
        (_summary?['totalSalesToday'] as num?)?.toDouble() ?? 0.0;
    final salesMonth =
        (_summary?['totalSalesThisMonth'] as num?)?.toDouble() ?? 0.0;
    final inventoryValue =
        (_summary?['totalInventoryValue'] as num?)?.toDouble() ?? 0.0;
    final lowStockCount =
        (_summary?['lowStockProductsCount'] as num?)?.toInt() ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6F9),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'لوحة التحكم',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: Color(0xFF111827),
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'نظرة عامة على المتجر',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            color: const Color(0xFF111827),
            onPressed: _fetchSummary,
            tooltip: 'تحديث',
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            color: const Color(0xFFEF4444),
            onPressed: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            tooltip: 'تسجيل الخروج',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSummary,
        color: const Color(0xFF3B82F6),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WelcomeUserCard(userEmail: widget.userEmail),
              const SizedBox(height: 28),

              _SectionTitle(title: 'ملخص الأداء', icon: Icons.insights_rounded),
              const SizedBox(height: 14),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF3B82F6),
                      strokeWidth: 3,
                    ),
                  ),
                )
              else
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.15,
                  children: [
                    _buildSummaryCard(
                      title: 'مبيعات اليوم',
                      value: salesToday.toStringAsFixed(2),
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFF10B981),
                    ),
                    _buildSummaryCard(
                      title: 'مبيعات الشهر',
                      value: salesMonth.toStringAsFixed(2),
                      icon: Icons.bar_chart_rounded,
                      color: const Color(0xFF3B82F6),
                    ),
                    _buildSummaryCard(
                      title: 'قيمة المخزون',
                      value: inventoryValue.toStringAsFixed(2),
                      icon: Icons.account_balance_wallet_rounded,
                      color: const Color(0xFFF59E0B),
                    ),
                    _buildSummaryCard(
                      title: 'نقص المخزون',
                      value: '$lowStockCount',
                      icon: Icons.warning_rounded,
                      color: const Color(0xFFEF4444),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LowStockScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

              const SizedBox(height: 32),

              _SectionTitle(
                title: 'الإجراءات السريعة',
                icon: Icons.grid_view_rounded,
              ),
              const SizedBox(height: 14),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.1,
                children: [
                  _buildActionCard(
                    icon: Icons.people_alt_rounded,
                    title: 'المستخدمين',
                    color: const Color(0xFF3B82F6),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UsersScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.category_rounded,
                    title: 'التصنيفات',
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CategoriesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.inventory_2_rounded,
                    title: 'المنتجات',
                    color: const Color(0xFFF97316),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProductsScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.storefront_rounded,
                    title: 'الموردين',
                    color: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SuppliersScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.analytics_rounded,
                    title: 'تقرير المخزون',
                    color: const Color(0xFFF59E0B),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InventoryReportScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.receipt_long_rounded,
                    title: 'سجل المبيعات',
                    color: const Color(0xFF14B8A6),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SalesHistoryScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.point_of_sale_rounded,
                    title: 'نقطة البيع',
                    color: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PosScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.add_shopping_cart_rounded,
                    title: 'شراء جديد',
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MakePurchaseScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.shopping_bag_rounded,
                    title: 'عرض المشتريات',
                    color: const Color(0xFF6366F1),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PurchasesListScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.warning_amber_rounded,
                    title: 'نقص المخزون',
                    color: const Color(0xFFEF4444),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LowStockScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.03),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const Spacer(),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.03),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF111827)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/core/api_config.dart';

import '../../../../core/services/core_api_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/login_screen.dart';
import '../../../auth/services/auth_service.dart';

class ProfileSettingsScreen extends StatefulWidget {
  final String? fallbackEmail;

  const ProfileSettingsScreen({super.key, this.fallbackEmail});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final CoreApiService _api = CoreApiService();
  String _fullName = 'جاري التحميل...';
  String _email = '';
  String _role = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final info = await _api.getCurrentUserFromToken();
    if (!mounted) return;
    setState(() {
      _fullName = info['fullName'] ?? 'مستخدم';
      _email = (info['email']?.isNotEmpty ?? false)
          ? info['email']!
          : (widget.fallbackEmail ?? '');
      _role = info['role'] ?? '';
    });
  }

  String _roleArabic(String role) {
    switch (role) {
      case 'Admin':
        return 'مدير النظام';
      case 'InventoryManager':
        return 'مدير المخزون';
      case 'PurchaseManager':
        return 'مدير المشتريات';
      case 'SalesEmployee':
        return 'موظف المبيعات';
      default:
        return role.isEmpty ? 'مستخدم' : role;
    }
  }

  String get _avatarAsset {
    switch (_role) {
      case 'Admin':
        return 'assets/images/roles/admin.png';
      case 'InventoryManager':
        return 'assets/images/roles/inventory_manager.png';
      case 'PurchaseManager':
        return 'assets/images/roles/purchase_manager.png';
      case 'SalesEmployee':
        return 'assets/images/roles/sales_employee.png';
      default:
        return '';
    }
  }

  void _showUnderConstruction(String featureName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$featureName: هذه الميزة تحت الإنشاء',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.brandOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = _fullName.trim().isEmpty
        ? '؟'
        : _fullName.trim()[0].toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'الملف الشخصي',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: Color(0xFF111827),
            letterSpacing: -0.5,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF111827)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // ⬅️ رجوع للـ Stretch
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.brandBlue.withValues(alpha: 0.08),
                      border: Border.all(
                        color: AppColors.brandBlue.withValues(alpha: 0.15),
                        width: 2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _avatarAsset.isEmpty
                        ? Center(
                            child: Text(
                              initial,
                              style: TextStyle(
                                color: AppColors.brandBlue,
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        : Image.asset(
                            _avatarAsset,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            // ignore: unnecessary_underscores
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                initial,
                                style: TextStyle(
                                  color: AppColors.brandBlue,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _fullName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _email,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.brandBlue.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      _roleArabic(_role),
                      style: TextStyle(
                        color: AppColors.brandBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            const _SectionTitle(
              title: 'بيانات الحساب',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 12),

            _buildListCard(
              children: [
                _buildListTile(
                  icon: Icons.verified_user_rounded,
                  iconColor: const Color(0xFF10B981),
                  title: 'حالة الحساب',
                  trailing: _buildStatusBadge('نشط', const Color(0xFF10B981)),
                ),
                _divider(),
                _buildListTile(
                  icon: Icons.badge_rounded,
                  iconColor: AppColors.brandBlue,
                  title: 'الصلاحية',
                  subtitle: _roleArabic(_role),
                ),
                _divider(),
                _buildListTile(
                  icon: Icons.dns_rounded,
                  iconColor: const Color(0xFF14B8A6),
                  title: 'الخادم المتصل',
                  subtitle: ApiConfig.baseUrl
                      .replaceAll('https://', '')
                      .replaceAll('http://', '')
                      .replaceAll('/api', ''),
                ),
              ],
            ),

            const SizedBox(height: 32),

            const _SectionTitle(
              title: 'الإعدادات والمميزات',
              icon: Icons.tune_rounded,
            ),
            const SizedBox(height: 12),

            _buildListCard(
              children: [
                _buildListTile(
                  icon: Icons.lock_reset_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  title: 'تغيير كلمة المرور',
                  subtitle: 'تحديث كلمة المرور الخاصة بحسابك',
                  onTap: () => _showUnderConstruction('تغيير كلمة المرور'),
                  trailing: _buildComingSoonBadge(),
                ),
                _divider(),
                _buildListTile(
                  icon: Icons.notifications_active_rounded,
                  iconColor: const Color(0xFFEF4444),
                  title: 'تنبيهات نقص المخزون',
                  subtitle: 'إشعارات فورية عند انخفاض الكميات',
                  onTap: () => _showUnderConstruction('تنبيهات نقص المخزون'),
                  trailing: _buildComingSoonBadge(),
                ),
                _divider(),
                _buildListTile(
                  icon: Icons.print_rounded,
                  iconColor: AppColors.brandBlue,
                  title: 'إعدادات الطابعة الحرارية',
                  subtitle: 'ربط طابعة الفواتير وتخصيص الشعار',
                  onTap: () => _showUnderConstruction('إعدادات الطابعة'),
                  trailing: _buildComingSoonBadge(),
                ),
                _divider(),
                _buildListTile(
                  icon: Icons.cloud_upload_rounded,
                  iconColor: const Color(0xFF8B5CF6),
                  title: 'النسخ الاحتياطي السحابي',
                  subtitle: 'حفظ نسخة احتياطية لبيانات المبيعات والمخزون',
                  onTap: () => _showUnderConstruction('النسخ الاحتياطي'),
                  trailing: _buildComingSoonBadge(),
                ),
                _divider(),
                _buildListTile(
                  icon: Icons.dark_mode_rounded,
                  iconColor: const Color(0xFF6366F1),
                  title: 'المظهر الليلي (Dark Mode)',
                  subtitle: 'تفعيل الوضع الداكن للتطبيق',
                  onTap: () => _showUnderConstruction('المظهر الليلي'),
                  trailing: _buildComingSoonBadge(),
                ),
              ],
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEF2F2),
                  foregroundColor: const Color(0xFFDC2626),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFFEE2E2)),
                  ),
                ),
                onPressed: () async {
                  await AuthService().logout();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout_rounded, size: 22),
                label: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: Color(0xFF111827),
        ),
      ),
      subtitle: subtitle != null
          ? Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          : null,
      trailing: trailing,
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 76, // عشان يبدأ بعد الأيقونة
      endIndent: 16,
      color: Color(0xFFF3F4F6),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.brandOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'قريباً',
        style: TextStyle(
          color: AppColors.brandOrange,
          fontSize: 11,
          fontWeight: FontWeight.w700,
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
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

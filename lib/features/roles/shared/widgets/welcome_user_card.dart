import 'package:material_ui/material_ui.dart';

import '../../../../core/services/core_api_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../pages/profile_settings_screen.dart';

class WelcomeUserCard extends StatefulWidget {
  final String userEmail;

  const WelcomeUserCard({super.key, required this.userEmail});

  @override
  State<WelcomeUserCard> createState() => _WelcomeUserCardState();
}

class _WelcomeUserCardState extends State<WelcomeUserCard> {
  final CoreApiService _api = CoreApiService();
  String _fullName = '';
  String _role = '';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final info = await _api.getCurrentUserFromToken();
    if (!mounted) return;
    setState(() {
      _fullName = info['fullName'] ?? '';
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
        return role;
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

  @override
  Widget build(BuildContext context) {
    final displayName = _fullName.isNotEmpty ? _fullName : widget.userEmail;
    final initial = displayName.trim().isEmpty
        ? '؟'
        : displayName.trim()[0].toUpperCase();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ProfileSettingsScreen(fallbackEmail: widget.userEmail),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.08),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),

                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          AppColors.brandBlue.withValues(alpha: 0.06),
                          Colors.white.withValues(alpha: 0.0),
                          AppColors.primary.withValues(alpha: 0.03),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: -30,
                  right: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.brandBlue.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  left: -20,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.brandBlue.withValues(alpha: 0.08),
                          border: Border.all(
                            color: AppColors.brandBlue.withValues(alpha: 0.15),
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _avatarAsset.isEmpty
                            ? Center(
                                child: Text(
                                  initial,
                                  style: TextStyle(
                                    color: AppColors.brandBlue,
                                    fontSize: 24,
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
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مرحباً،',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF111827),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.userEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (_role.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandBlue.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _roleArabic(_role),
                                  style: TextStyle(
                                    color: AppColors.brandBlue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.settings_rounded,
                          color: Colors.grey[600],
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

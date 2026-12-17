import 'package:material_ui/material_ui.dart';

import '../../../../core/services/core_api_service.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final CoreApiService _api = CoreApiService();

  List<dynamic> _users = [];
  bool _isLoading = true;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.get('/Auth/users');
      if (!mounted) return;
      setState(() {
        _users = data as List<dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _showAddUserDialog() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String selectedRole = 'SalesEmployee';
    final formKey = GlobalKey<FormState>();

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _U.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_add_alt_1_rounded,
                          color: _U.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'إضافة مستخدم جديد',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 19,
                                color: _U.textDark,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'املأ البيانات لإنشاء حساب جديد',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                color: _U.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Form(
                    key: formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: _inputDecoration(
                            label: 'الاسم الكامل',
                            hint: 'مثال: أحمد محمد',
                            icon: Icons.person_outline_rounded,
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'مطلوب' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration(
                            label: 'البريد الإلكتروني',
                            hint: 'name@vendora.com',
                            icon: Icons.alternate_email_rounded,
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'مطلوب' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: _inputDecoration(
                            label: 'كلمة المرور',
                            hint: '6 أحرف على الأقل',
                            icon: Icons.lock_outline_rounded,
                          ),
                          validator: (v) => v == null || v.length < 6
                              ? 'كلمة المرور 6 أحرف على الأقل'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: selectedRole,
                          decoration: _inputDecoration(
                            label: 'الدور الوظيفي',
                            icon: Icons.workspace_premium_outlined,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Admin',
                              child: Text('أدمن'),
                            ),
                            DropdownMenuItem(
                              value: 'InventoryManager',
                              child: Text('مدير مخزون'),
                            ),
                            DropdownMenuItem(
                              value: 'PurchaseManager',
                              child: Text('مدير مشتريات'),
                            ),
                            DropdownMenuItem(
                              value: 'SalesEmployee',
                              child: Text('موظف مبيعات'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedRole = val);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: TextButton.styleFrom(
                            foregroundColor: _U.textMuted,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'إلغاء',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              Navigator.pop(context, true);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _U.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'إضافة',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (created == true) {
      try {
        await _api.post('/Auth/register', {
          'fullName': nameController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text,
          'role': selectedRole,
        });
        if (!mounted) return;
        _showSnackBar('تم إضافة المستخدم بنجاح');
        _fetchUsers();
      } catch (e) {
        if (!mounted) return;
        _showSnackBar(
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? _U.danger : _U.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        elevation: 6,
      ),
    );
  }

  List<dynamic> get _filteredUsers {
    if (_searchQuery.isEmpty) return _users;
    final q = _searchQuery.toLowerCase();
    return _users.where((u) {
      final m = u as Map<String, dynamic>;
      final name = (m['fullName'] ?? '').toString().toLowerCase();
      final email = (m['email'] ?? '').toString().toLowerCase();
      final role = (m['role'] ?? '').toString().toLowerCase();
      return name.contains(q) || email.contains(q) || role.contains(q);
    }).toList();
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, color: _U.primary, size: 22),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(
        color: _U.textMuted,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(
        color: Color(0xFFB0B7C3),
        fontWeight: FontWeight.w500,
      ),
      border: _U.inputBorder(),
      enabledBorder: _U.inputBorder(),
      focusedBorder: _U.inputBorder(color: _U.primary, width: 1.6),
      errorBorder: _U.inputBorder(color: _U.danger),
      focusedErrorBorder: _U.inputBorder(color: _U.danger, width: 1.6),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _U.bg,
      appBar: AppBar(
        backgroundColor: _U.card,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: Colors.black26,
        centerTitle: false,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المستخدمين',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: _U.textDark,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${_users.length} مستخدم مسجّل',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: _U.textMuted,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Container(
              decoration: BoxDecoration(
                color: _U.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: _fetchUsers,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                color: _U.primary,
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddUserDialog,
        backgroundColor: _U.primary,
        foregroundColor: Colors.white,
        elevation: 6,
        extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
        label: const Text(
          'مستخدم جديد',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: _U.textDark,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو البريد أو الدور…',
                hintStyle: const TextStyle(
                  color: Color(0xFFB0B7C3),
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: _U.textMuted,
                ),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: _U.textMuted,
                          size: 20,
                        ),
                      ),
                filled: true,
                fillColor: _U.card,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _U.primary, width: 1.5),
                ),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: _U.primary,
                      strokeWidth: 2.5,
                    ),
                  )
                : _filteredUsers.isEmpty
                ? _EmptyState(
                    hasUsers: _users.isNotEmpty,
                    onReset: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : RefreshIndicator(
                    onRefresh: _fetchUsers,
                    color: _U.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user =
                            _filteredUsers[index] as Map<String, dynamic>;
                        return _UserCard(user: user);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final role = user['role']?.toString() ?? '-';
    final name = user['fullName']?.toString() ?? '-';
    final email = user['email']?.toString() ?? '-';
    final meta = _roleMeta(role);
    final initial = name.trim().isEmpty ? '؟' : name.trim()[0].toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _U.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _RoleAvatar(role: role, initial: initial, color: meta.color),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: _U.textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.alternate_email_rounded,
                        size: 13,
                        color: _U.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: _U.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _RoleBadge(meta: meta, label: _roleLabel(role)),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _U.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: _U.primary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleAvatar extends StatelessWidget {
  final String role;
  final String initial;
  final Color color;
  final double size;

  const _RoleAvatar({
    required this.role,
    required this.initial,
    required this.color,
    // ignore: unused_element_parameter
    this.size = 100,
  });

  String get _assetPath {
    switch (role) {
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: _assetPath.isEmpty
          ? _initialFallback()
          : Image.asset(
              _assetPath,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              // ignore: unnecessary_underscores
              errorBuilder: (_, __, ___) => _initialFallback(),
            ),
    );
  }

  Widget _initialFallback() {
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final _RoleMeta meta;
  final String label;
  const _RoleBadge({required this.meta, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: meta.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: meta.color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: meta.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: meta.color,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasUsers;
  final VoidCallback onReset;
  const _EmptyState({required this.hasUsers, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _U.primarySoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _U.primary.withValues(alpha: 0.15),
                  width: 2,
                ),
              ),
              child: Icon(
                hasUsers
                    ? Icons.search_off_rounded
                    : Icons.people_outline_rounded,
                size: 44,
                color: _U.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              hasUsers ? 'لا توجد نتائج مطابقة' : 'لا يوجد مستخدمون',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: _U.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasUsers
                  ? 'جرّب تعديل كلمة البحث'
                  : 'اضغط على زر "مستخدم جديد" لإضافة أول مستخدم',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: _U.textMuted,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            if (hasUsers) ...[
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'مسح البحث',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: _U.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: _U.primary.withValues(alpha: 0.25)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoleMeta {
  final String label;
  final Color color;
  const _RoleMeta(this.label, this.color);
}

_RoleMeta _roleMeta(String role) {
  switch (role) {
    case 'Admin':
      return _RoleMeta('أدمن', const Color(0xFF3B82F6));
    case 'InventoryManager':
      return _RoleMeta('مدير مخزون', const Color(0xFF8B5CF6));
    case 'PurchaseManager':
      return _RoleMeta('مدير مشتريات', const Color(0xFFF59E0B));
    case 'SalesEmployee':
      return _RoleMeta('موظف مبيعات', const Color(0xFF10B981));
    default:
      return _RoleMeta(role, const Color(0xFF6B7280));
  }
}

String _roleLabel(String role) => _roleMeta(role).label;

class _U {
  static const Color primary = Color(0xFF3B82F6);
  static const Color primarySoft = Color(0xFFEFF4FF);
  static const Color bg = Color(0xFFF7F8FA);
  static const Color card = Colors.white;
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color success = Color(0xFF10B981);
  static const Color danger = Color(0xFFEF4444);
  // ignore: unused_field
  static const Color warning = Color(0xFFF59E0B);

  static OutlineInputBorder inputBorder({Color? color, double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color ?? Colors.black12, width: width),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../services/purchase_service.dart';

class MakePurchaseScreen extends StatefulWidget {
  const MakePurchaseScreen({super.key});

  @override
  State<MakePurchaseScreen> createState() => _MakePurchaseScreenState();
}

class _MakePurchaseScreenState extends State<MakePurchaseScreen> {
  final PurchaseService _purchaseService = PurchaseService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitCostController = TextEditingController();

  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _productController = TextEditingController();

  List<dynamic> _suppliers = [];
  List<dynamic> _products = [];
  int? _selectedSupplierId;
  int? _selectedProductId;

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitCostController.dispose();
    _supplierController.dispose();
    _productController.dispose();
    super.dispose();
  }

  Future<void> _loadFormData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _purchaseService.getSuppliers(),
        _purchaseService.getProducts(),
      ]);

      if (!mounted) return;
      setState(() {
        _suppliers = results[0];
        _products = results[1];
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

  Future<void> _submitPurchase() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSupplierId == null || _selectedProductId == null) {
      _showSnackBar('يرجى اختيار المورد والمنتج', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final quantity = int.parse(_quantityController.text.trim());
      final unitCost = double.parse(_unitCostController.text.trim());

      await _purchaseService.createPurchase(
        _selectedSupplierId!,
        _selectedProductId!,
        quantity,
        unitCost,
      );

      if (!mounted) return;
      _showSnackBar('تم تسجيل عملية الشراء وتحديث المخزون بنجاح');
      _formKey.currentState!.reset();
      _quantityController.clear();
      _unitCostController.clear();
      _supplierController.clear();
      _productController.clear();
      setState(() {
        _selectedSupplierId = null;
        _selectedProductId = null;
        _isSubmitting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError
            ? const Color(0xFFEF4444)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    IconData? icon,
    IconData? suffixIcon,
    VoidCallback? onSuffixTap,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Color(0xFF6B7280),
      ),
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: const Color(0xFF6B7280)),
      suffixIcon: suffixIcon == null
          ? null
          : IconButton(
              icon: Icon(suffixIcon, color: const Color(0xFF6B7280)),
              onPressed: onSuffixTap,
            ),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
      ),
    );
  }

  Future<void> _showPicker({
    required String title,
    required List<dynamic> items,
    required int? selectedId,
    required TextEditingController displayController,
    required ValueChanged<int> onSelect,
    required String searchKey,
  }) async {
    final searchController = TextEditingController();
    String searchQuery = '';

    final selectedResult = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setBottomSheetState) {
          final filtered = items.where((item) {
            final map = item as Map<String, dynamic>;
            final value = (map[searchKey] ?? '').toString().toLowerCase();
            return value.contains(searchQuery.toLowerCase());
          }).toList();

          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF3F4F6),
                          foregroundColor: const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: searchController,
                    onChanged: (v) =>
                        setBottomSheetState(() => searchQuery = v.trim()),
                    decoration: InputDecoration(
                      hintText: 'ابحث...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF6B7280),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF8B5CF6),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد نتائج',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item =
                                filtered[index] as Map<String, dynamic>;
                            final itemId = item['id'] as int;
                            final isSelected = itemId == selectedId;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF8B5CF6)
                                          .withValues(alpha: 0.05)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF8B5CF6)
                                            .withValues(alpha: 0.2)
                                      : Colors.grey.withValues(alpha: 0.08),
                                ),
                              ),
                              child: ListTile(
                                onTap: () => Navigator.pop(context, itemId),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                title: Text(
                                  item[searchKey]?.toString() ?? '',
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    fontSize: 15,
                                    color: isSelected
                                        ? const Color(0xFF8B5CF6)
                                        : const Color(0xFF111827),
                                  ),
                                ),
                                trailing: isSelected
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        color: Color(0xFF8B5CF6),
                                        size: 24,
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (selectedResult != null) {
      onSelect(selectedResult);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final unitCost = double.tryParse(_unitCostController.text) ?? 0.0;
    final total = quantity * unitCost;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'شراء جديد',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: Color(0xFF111827),
            letterSpacing: -0.5,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF111827)),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B5CF6),
                strokeWidth: 2.5,
              ),
            )
          : GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionTitle(
                        title: 'بيانات المورد والمنتج',
                        icon: Icons.storefront_rounded,
                      ),
                      const SizedBox(height: 12),

                      _buildCard(
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () {
                                _showPicker(
                                  title: 'اختر المورد',
                                  items: _suppliers,
                                  selectedId: _selectedSupplierId,
                                  displayController: _supplierController,
                                  searchKey: 'name',
                                  onSelect: (id) {
                                    final supplier = _suppliers.firstWhere(
                                      (s) =>
                                          (s as Map<String, dynamic>)['id'] ==
                                          id,
                                    ) as Map<String, dynamic>;
                                    setState(() {
                                      _selectedSupplierId = id;
                                      _supplierController.text =
                                          supplier['name']?.toString() ?? '';
                                    });
                                  },
                                );
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: IgnorePointer(
                                child: TextFormField(
                                  controller: _supplierController,
                                  readOnly: true,
                                  decoration: _inputDecoration(
                                    label: 'المورد',
                                    hint: 'اختر المورد...',
                                    icon: Icons.store_rounded,
                                    suffixIcon:
                                        Icons.keyboard_arrow_down_rounded,
                                  ),
                                  validator: (value) {
                                    if (_selectedSupplierId == null) {
                                      return 'يرجى اختيار المورد';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            InkWell(
                              onTap: () {
                                _showPicker(
                                  title: 'اختر المنتج',
                                  items: _products,
                                  selectedId: _selectedProductId,
                                  displayController: _productController,
                                  searchKey: 'name',
                                  onSelect: (id) {
                                    final product = _products.firstWhere(
                                      (p) =>
                                          (p as Map<String, dynamic>)['id'] ==
                                          id,
                                    ) as Map<String, dynamic>;
                                    setState(() {
                                      _selectedProductId = id;
                                      _productController.text =
                                          product['name']?.toString() ?? '';
                                    });
                                  },
                                );
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: IgnorePointer(
                                child: TextFormField(
                                  controller: _productController,
                                  readOnly: true,
                                  decoration: _inputDecoration(
                                    label: 'المنتج',
                                    hint: 'اختر المنتج...',
                                    icon: Icons.inventory_2_rounded,
                                    suffixIcon:
                                        Icons.keyboard_arrow_down_rounded,
                                  ),
                                  validator: (value) {
                                    if (_selectedProductId == null) {
                                      return 'يرجى اختيار المنتج';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      const _SectionTitle(
                        title: 'تفاصيل الطلب',
                        icon: Icons.shopping_cart_rounded,
                      ),
                      const SizedBox(height: 12),

                      _buildCard(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _quantityController,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => setState(() {}),
                                    decoration: _inputDecoration(
                                      label: 'الكمية',
                                      icon: Icons.numbers_rounded,
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'يرجى إدخال الكمية';
                                      }
                                      final parsed = int.tryParse(value.trim());
                                      if (parsed == null || parsed <= 0) {
                                        return 'كمية خاطئة';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _unitCostController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    onChanged: (_) => setState(() {}),
                                    decoration: _inputDecoration(
                                      label: 'تكلفة الوحدة',
                                      icon: Icons.attach_money_rounded,
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'يرجى إدخال التكلفة';
                                      }
                                      final parsed = double.tryParse(
                                        value.trim(),
                                      );
                                      if (parsed == null || parsed < 0) {
                                        return 'تكلفة خاطئة';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            if (quantity > 0 && unitCost > 0)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B5CF6)
                                      .withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFF8B5CF6)
                                        .withValues(alpha: 0.15),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.receipt_long_rounded,
                                          color: Color(0xFF8B5CF6),
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'إجمالي الفاتورة:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: Color(0xFF4C1D95),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      total.toStringAsFixed(2),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                        color: Color(0xFF8B5CF6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      SizedBox(
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submitPurchase,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B5CF6),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_circle_rounded),
                          label: Text(
                            _isSubmitting ? 'جاري التسجيل...' : 'تأكيد الشراء',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: child,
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

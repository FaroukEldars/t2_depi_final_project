import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/paginated_list_view.dart';
import '../services/inventory_service.dart';

class StockMovementsScreen extends StatefulWidget {
  const StockMovementsScreen({super.key});

  @override
  State<StockMovementsScreen> createState() => _StockMovementsScreenState();
}

class _StockMovementsScreenState extends State<StockMovementsScreen> {
  final InventoryService _inventoryService = InventoryService();

  final List<dynamic> _movements = [];
  int _totalCount = 0;
  int _pageNumber = 1;
  static const int _pageSize = 10;
  bool _isLoading = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _fetchMovements(reset: true);
  }

  Future<void> _fetchMovements({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _pageNumber = 1;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    try {
      final page = await _inventoryService.getStockMovements(
        pageNumber: _pageNumber,
        pageSize: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        if (reset) _movements.clear();
        _movements.addAll(page.data);
        _totalCount = page.totalCount;
        _pageNumber++;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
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

  String _formatDate(dynamic rawDate) {
    if (rawDate == null) return '-';
    final parsed = DateTime.tryParse(rawDate.toString());
    if (parsed == null) return rawDate.toString();
    final local = parsed.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d  $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'حركة المخزون',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: Color(0xFF111827),
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                color: const Color(0xFF111827),
                onPressed: () => _fetchMovements(reset: true),
                tooltip: 'تحديث',
              ),
            ),
          ),
        ],
      ),
      body: PaginatedListView(
        items: _movements,
        totalCount: _totalCount,
        isLoading: _isLoading,
        isLoadingMore: _isLoadingMore,
        emptyMessage: 'لا توجد حركات مسجلة',
        onRefresh: () => _fetchMovements(reset: true),
        onLoadMore: () => _fetchMovements(reset: false),
        itemBuilder: (context, rawItem, index) {
          final movement = rawItem as Map<String, dynamic>;
          final productName =
              movement['productName']?.toString() ?? 'غير معروف';
          final quantity = (movement['quantity'] as num?)?.toInt() ?? 0;
          final reason = movement['reason']?.toString() ?? '-';
          final dateText = _formatDate(movement['createdAt']);
          final isPositive = quantity >= 0;

          return _MovementCard(
            productName: productName,
            quantity: quantity,
            reason: reason,
            dateText: dateText,
            isPositive: isPositive,
          );
        },
      ),
    );
  }
}

class _MovementCard extends StatelessWidget {
  final String productName;
  final int quantity;
  final String reason;
  final String dateText;
  final bool isPositive;

  const _MovementCard({
    required this.productName,
    required this.quantity,
    required this.reason,
    required this.dateText,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = isPositive
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(width: 6, color: themeColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: themeColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              isPositive
                                  ? Icons.south_west_rounded
                                  : Icons.north_east_rounded,
                              color: themeColor,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              productName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: themeColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: themeColor.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Text(
                              isPositive ? '+$quantity' : '$quantity',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: themeColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 14,
                                  color: Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'السبب: $reason',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF6B7280),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                dateText,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

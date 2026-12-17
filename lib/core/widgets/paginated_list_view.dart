import 'package:material_ui/material_ui.dart';

class PaginatedListView extends StatelessWidget {
  final List<dynamic> items;
  final int totalCount;
  final bool isLoading;
  final bool isLoadingMore;
  final String emptyMessage;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final Widget Function(BuildContext context, dynamic item, int index) itemBuilder;

  const PaginatedListView({
    super.key,
    required this.items,
    required this.totalCount,
    required this.isLoading,
    required this.isLoadingMore,
    required this.emptyMessage,
    required this.onRefresh,
    required this.onLoadMore,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return Center(
        child: Text(emptyMessage, style: const TextStyle(fontSize: 16)),
      );
    }

    final hasMore = items.length < totalCount;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: isLoadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton.icon(
                        onPressed: onLoadMore,
                        icon: const Icon(Icons.expand_more),
                        label: const Text('تحميل المزيد'),
                      ),
              ),
            );
          }
          return itemBuilder(context, items[index], index);
        },
      ),
    );
  }
}

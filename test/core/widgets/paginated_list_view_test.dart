import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vendoraappv1/core/widgets/paginated_list_view.dart';

import '../../helpers/test_helpers.dart';

Widget _build({
  List<dynamic> items = const [],
  int totalCount = 0,
  bool isLoading = false,
  bool isLoadingMore = false,
  String emptyMessage = 'لا توجد بيانات',
  Future<void> Function()? onRefresh,
  VoidCallback? onLoadMore,
}) {
  return wrapApp(
    Scaffold(
      body: PaginatedListView(
        items: items,
        totalCount: totalCount,
        isLoading: isLoading,
        isLoadingMore: isLoadingMore,
        emptyMessage: emptyMessage,
        onRefresh: onRefresh ?? () async {},
        onLoadMore: onLoadMore ?? () {},
        itemBuilder: (context, item, index) => ListTile(title: Text('$item')),
      ),
    ),
  );
}

void main() {
  testWidgets('وقت التحميل بيظهر spinner بس', (tester) async {
    await tester.pumpWidget(_build(isLoading: true, items: ['a']));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('a'), findsNothing);
  });

  testWidgets('القائمة الفاضية بتظهر رسالة', (tester) async {
    await tester.pumpWidget(_build(emptyMessage: 'لا توجد منتجات'));

    expect(find.text('لا توجد منتجات'), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('بيعرض العناصر عن طريق itemBuilder', (tester) async {
    await tester.pumpWidget(
      _build(items: ['منتج 1', 'منتج 2', 'منتج 3'], totalCount: 3),
    );

    expect(find.text('منتج 1'), findsOneWidget);
    expect(find.text('منتج 2'), findsOneWidget);
    expect(find.text('منتج 3'), findsOneWidget);
  });

  testWidgets('لو كل العناصر اتحمّلت مفيش زرار "تحميل المزيد"', (tester) async {
    await tester.pumpWidget(_build(items: ['a', 'b'], totalCount: 2));

    expect(find.text('تحميل المزيد'), findsNothing);
  });

  testWidgets('لو فيه صفحات تانية بيظهر الزرار ويستدعي onLoadMore',
      (tester) async {
    var loadMoreCalls = 0;
    await tester.pumpWidget(
      _build(
        items: ['a', 'b'],
        totalCount: 10,
        onLoadMore: () => loadMoreCalls++,
      ),
    );

    expect(find.text('تحميل المزيد'), findsOneWidget);
    await tester.tap(find.text('تحميل المزيد'));
    await tester.pump();

    expect(loadMoreCalls, 1);
  });

  testWidgets('وقت تحميل الصفحة التالية الزرار بيتبدّل بـ spinner',
      (tester) async {
    await tester.pumpWidget(
      _build(items: ['a', 'b'], totalCount: 10, isLoadingMore: true),
    );

    expect(find.text('تحميل المزيد'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('السحب للتحديث بيستدعي onRefresh', (tester) async {
    var refreshed = false;
    final items = List.generate(30, (i) => 'عنصر $i'); // لازم القائمة تبقى قابلة للتمرير

    await tester.pumpWidget(
      _build(
        items: items,
        totalCount: 30,
        onRefresh: () async => refreshed = true,
      ),
    );

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(refreshed, isTrue);
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vendoraappv1/features/roles/admin/services/reports_service.dart';
import 'package:vendoraappv1/features/roles/inventory/services/inventory_service.dart';
import 'package:vendoraappv1/features/roles/purchase/services/purchase_service.dart';
import 'package:vendoraappv1/features/roles/sales/services/sales_service.dart';

import '../../helpers/test_helpers.dart';

/// بيسجّل آخر طلب ويرد بالـ [body] المطلوب.
class _Recorder {
  late http.Request last;
  final Object? body;
  _Recorder(this.body);

  MockClient get client => MockClient((req) async {
        last = req;
        return jsonResponse(body);
      });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => mockSecureStorage({'token': 'tok'}));

  group('SalesService', () {
    test('getProducts بيطلب أول 100 منتج ويرجّع data بس', () async {
      final rec = _Recorder({
        'totalCount': 2,
        'data': [
          {'id': 1},
          {'id': 2},
        ],
      });

      final products =
          await withMockClient(rec.client, () => SalesService().getProducts());

      expect(rec.last.url.path, '/api/Products');
      expect(rec.last.url.queryParameters,
          {'pageNumber': '1', 'pageSize': '100'});
      expect(products.length, 2);
    });

    test('createSale بيبعت طريقة الدفع والأصناف', () async {
      final rec = _Recorder({'id': 99, 'total': 150.0});
      final items = [
        {'productId': 1, 'quantity': 2},
      ];

      final result = await withMockClient(
        rec.client,
        () => SalesService().createSale('Cash', items),
      );

      expect(rec.last.method, 'POST');
      expect(rec.last.url.path, '/api/Sales');
      expect(jsonDecode(rec.last.body),
          {'paymentMethod': 'Cash', 'items': items});
      expect(result['id'], 99);
    });

    test('getSalesHistory من غير تواريخ → من غير query', () async {
      final rec = _Recorder([]);
      await withMockClient(rec.client, () => SalesService().getSalesHistory());

      expect(rec.last.url.path, '/api/Reports/sales-history');
      expect(rec.last.url.query, isEmpty);
    });

    test('getSalesHistory بالتواريخ → yyyy-MM-dd', () async {
      final rec = _Recorder([]);
      await withMockClient(
        rec.client,
        () => SalesService().getSalesHistory(
          startDate: DateTime(2026, 12, 1, 14, 30),
          endDate: DateTime(2026, 12, 16),
        ),
      );

      expect(rec.last.url.queryParameters,
          {'startDate': '2026-12-01', 'endDate': '2026-12-16'});
    });

    test('getSalesHistory بتاريخ البداية بس', () async {
      final rec = _Recorder([]);
      await withMockClient(
        rec.client,
        () => SalesService().getSalesHistory(startDate: DateTime(2026, 1, 5)),
      );
      expect(rec.last.url.queryParameters, {'startDate': '2026-01-05'});
    });

    test('getSaleDetails', () async {
      final rec = _Recorder({'id': 5});
      final r =
          await withMockClient(rec.client, () => SalesService().getSaleDetails(5));
      expect(rec.last.url.path, '/api/Sales/5');
      expect(r['id'], 5);
    });
  });

  group('InventoryService', () {
    test('getInventoryReport بالقيم الافتراضية', () async {
      final rec = _Recorder({'totalCount': 0, 'data': []});
      await withMockClient(
          rec.client, () => InventoryService().getInventoryReport());

      expect(rec.last.url.path, '/api/Inventory/report');
      expect(rec.last.url.queryParameters,
          {'pageNumber': '1', 'pageSize': '10'});
    });

    test('getStockMovements بصفحة مخصّصة', () async {
      final rec = _Recorder({'totalCount': 0, 'data': []});
      await withMockClient(
        rec.client,
        () => InventoryService().getStockMovements(pageNumber: 3, pageSize: 25),
      );

      expect(rec.last.url.path, '/api/Inventory/movements');
      expect(rec.last.url.queryParameters,
          {'pageNumber': '3', 'pageSize': '25'});
    });

    test('adjustStock بيبعت المنتج والكمية والسبب', () async {
      final rec = _Recorder(null);
      await withMockClient(
        rec.client,
        () => InventoryService().adjustStock(4, -3, 'تالف'),
      );

      expect(rec.last.method, 'POST');
      expect(rec.last.url.path, '/api/Inventory/adjust');
      expect(jsonDecode(rec.last.body),
          {'productId': 4, 'quantity': -3, 'reason': 'تالف'});
    });
  });

  group('PurchaseService', () {
    test('getSuppliers', () async {
      final rec = _Recorder([
        {'id': 1, 'name': 'مورد'},
      ]);
      final list = await withMockClient(
          rec.client, () => PurchaseService().getSuppliers());

      expect(rec.last.url.path, '/api/Suppliers');
      expect(list.length, 1);
    });

    test('getPurchases بيدعم الـ pagination', () async {
      final rec = _Recorder({'totalCount': 0, 'data': []});
      await withMockClient(
        rec.client,
        () => PurchaseService().getPurchases(pageNumber: 2, pageSize: 5),
      );
      expect(rec.last.url.path, '/api/Purchases');
      expect(rec.last.url.queryParameters,
          {'pageNumber': '2', 'pageSize': '5'});
    });

    test('createPurchase بيبعت كل الحقول', () async {
      final rec = _Recorder(null);
      await withMockClient(
        rec.client,
        () => PurchaseService().createPurchase(1, 2, 30, 12.5),
      );

      expect(rec.last.method, 'POST');
      expect(jsonDecode(rec.last.body), {
        'supplierId': 1,
        'productId': 2,
        'quantity': 30,
        'unitCost': 12.5,
      });
    });

    test('الخطأ من السيرفر بيوصل للمستدعي', () async {
      final client = MockClient(
        (_) async => jsonResponse({'message': 'المورد غير موجود'}, 400),
      );
      expect(
        withMockClient(client, () => PurchaseService().createPurchase(9, 2, 1, 1)),
        throwsA(predicate((e) => e.toString().contains('المورد غير موجود'))),
      );
    });
  });

  group('ReportsService', () {
    test('getDashboardSummary', () async {
      final rec = _Recorder({'totalSalesToday': 1200});
      final r = await withMockClient(
          rec.client, () => ReportsService().getDashboardSummary());

      expect(rec.last.url.path, '/api/Reports/dashboard-summary');
      expect(r['totalSalesToday'], 1200);
    });

    test('getLowStock بالـ threshold الافتراضي = 10', () async {
      final rec = _Recorder([]);
      await withMockClient(rec.client, () => ReportsService().getLowStock());
      expect(rec.last.url.queryParameters, {'threshold': '10'});
    });

    test('getLowStock بـ threshold مخصّص', () async {
      final rec = _Recorder([]);
      await withMockClient(
          rec.client, () => ReportsService().getLowStock(threshold: 3));
      expect(rec.last.url.queryParameters, {'threshold': '3'});
    });
  });
}

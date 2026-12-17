import 'package:flutter_test/flutter_test.dart';
import 'package:vendoraappv1/core/models/paged_response.dart';

void main() {
  group('PagedResponse.fromJson', () {
    test('يقرأ الـ Map كامل', () {
      final r = PagedResponse.fromJson({
        'totalCount': 25,
        'pageNumber': 2,
        'pageSize': 10,
        'data': [1, 2, 3],
      });
      expect(r.totalCount, 25);
      expect(r.pageNumber, 2);
      expect(r.pageSize, 10);
      expect(r.data, [1, 2, 3]);
    });

    test('لو الـ API رجّع List مباشرة بيتعامل معاها كصفحة واحدة', () {
      final r = PagedResponse.fromJson([
        {'id': 1},
        {'id': 2},
      ]);
      expect(r.totalCount, 2);
      expect(r.pageNumber, 1);
      expect(r.pageSize, 2);
      expect(r.data.length, 2);
    });

    test('List فاضية', () {
      final r = PagedResponse.fromJson([]);
      expect(r.totalCount, 0);
      expect(r.data, isEmpty);
    });

    test('القيم الناقصة بترجع للـ defaults', () {
      final r = PagedResponse.fromJson(<String, dynamic>{});
      expect(r.totalCount, 0);
      expect(r.pageNumber, 1);
      expect(r.pageSize, 10);
      expect(r.data, isEmpty);
    });

    test('الأرقام العشرية (double) بتتحول لـ int', () {
      final r = PagedResponse.fromJson({
        'totalCount': 5.0,
        'pageNumber': 1.0,
        'pageSize': 5.0,
        'data': [],
      });
      expect(r.totalCount, 5);
      expect(r.pageSize, 5);
    });

    test('data = null ما بتكسرش', () {
      final r = PagedResponse.fromJson({'totalCount': 3, 'data': null});
      expect(r.data, isEmpty);
    });
  });
}

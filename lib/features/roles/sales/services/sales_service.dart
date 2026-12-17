import '../../../../core/models/paged_response.dart';
import '../../../../core/services/core_api_service.dart';

class SalesService {
  final CoreApiService _api = CoreApiService();

  Future<List<dynamic>> getProducts() async {
    final data = await _api.get('/Products?pageNumber=1&pageSize=100');
    final paged = PagedResponse.fromJson(data);
    return paged.data;
  }

  Future<Map<String, dynamic>> createSale(
    String paymentMethod,
    List<Map<String, dynamic>> items,
  ) async {
    final data = await _api.post('/Sales', {
      'paymentMethod': paymentMethod,
      'items': items,
    });
    return data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getSalesHistory({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final params = <String>[];
    if (startDate != null) {
      params.add('startDate=${startDate.toIso8601String().split('T').first}');
    }
    if (endDate != null) {
      params.add('endDate=${endDate.toIso8601String().split('T').first}');
    }
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    final data = await _api.get('/Reports/sales-history$query');
    return data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getSaleDetails(int saleId) async {
    final data = await _api.get('/Sales/$saleId');
    return data as Map<String, dynamic>;
  }
}

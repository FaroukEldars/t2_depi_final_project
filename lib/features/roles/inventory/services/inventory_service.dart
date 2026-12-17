import '../../../../core/models/paged_response.dart';
import '../../../../core/services/core_api_service.dart';

class InventoryService {
  final CoreApiService _api = CoreApiService();

  Future<PagedResponse> getInventoryReport({
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final data = await _api.get(
      '/Inventory/report?pageNumber=$pageNumber&pageSize=$pageSize',
    );
    return PagedResponse.fromJson(data);
  }

  Future<PagedResponse> getStockMovements({
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final data = await _api.get(
      '/Inventory/movements?pageNumber=$pageNumber&pageSize=$pageSize',
    );
    return PagedResponse.fromJson(data);
  }

  Future<void> adjustStock(int productId, int quantity, String reason) async {
    await _api.post('/Inventory/adjust', {
      'productId': productId,
      'quantity': quantity,
      'reason': reason,
    });
  }
}

import '../../../../core/models/paged_response.dart';
import '../../../../core/services/core_api_service.dart';

class PurchaseService {
  final CoreApiService _api = CoreApiService();

  Future<List<dynamic>> getProducts() async {
    final data = await _api.get('/Products?pageNumber=1&pageSize=100');
    final paged = PagedResponse.fromJson(data);
    return paged.data;
  }

  Future<List<dynamic>> getSuppliers() async {
    final data = await _api.get('/Suppliers');
    return data as List<dynamic>;
  }

  Future<PagedResponse> getPurchases({
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final data = await _api.get(
      '/Purchases?pageNumber=$pageNumber&pageSize=$pageSize',
    );
    return PagedResponse.fromJson(data);
  }

  Future<void> createPurchase(
    int supplierId,
    int productId,
    int quantity,
    double unitCost,
  ) async {
    await _api.post('/Purchases', {
      'supplierId': supplierId,
      'productId': productId,
      'quantity': quantity,
      'unitCost': unitCost,
    });
  }
}

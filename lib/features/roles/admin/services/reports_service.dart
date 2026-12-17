import '../../../../core/services/core_api_service.dart';

class ReportsService {
  final CoreApiService _api = CoreApiService();

  Future<Map<String, dynamic>> getDashboardSummary() async {
    final data = await _api.get('/Reports/dashboard-summary');
    return data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getLowStock({int threshold = 10}) async {
    final data = await _api.get('/Reports/low-stock?threshold=$threshold');
    return data as List<dynamic>;
  }
}

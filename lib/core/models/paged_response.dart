class PagedResponse {
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final List<dynamic> data;

  PagedResponse({
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
    required this.data,
  });

  factory PagedResponse.fromJson(dynamic json) {
    if (json is List<dynamic>) {
      return PagedResponse(
        totalCount: json.length,
        pageNumber: 1,
        pageSize: json.length,
        data: json,
      );
    }
    final map = json as Map<String, dynamic>;
    return PagedResponse(
      totalCount: (map['totalCount'] as num?)?.toInt() ?? 0,
      pageNumber: (map['pageNumber'] as num?)?.toInt() ?? 1,
      pageSize: (map['pageSize'] as num?)?.toInt() ?? 10,
      data: (map['data'] as List<dynamic>?) ?? [],
    );
  }
}

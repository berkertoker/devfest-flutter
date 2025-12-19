class StrapiMeta {
  final StrapiPagination pagination;

  StrapiMeta({required this.pagination});

  factory StrapiMeta.fromJson(Map<String, dynamic> json) {
    return StrapiMeta(
      pagination: StrapiPagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class StrapiPagination {
  final int page;
  final int pageSize;
  final int pageCount;
  final int total;

  StrapiPagination({
    required this.page,
    required this.pageSize,
    required this.pageCount,
    required this.total,
  });

  factory StrapiPagination.fromJson(Map<String, dynamic> json) {
    return StrapiPagination(
      page: json['page'] ?? 1,
      pageSize: json['pageSize'] ?? 10,
      pageCount: json['pageCount'] ?? 1,
      total: json['total'] ?? 0,
    );
  }

  bool get hasNextPage => page < pageCount;
  bool get hasPreviousPage => page > 1;
}

class StrapiListResponse<T> {
  final List<T> data;
  final StrapiMeta meta;

  StrapiListResponse({
    required this.data,
    required this.meta,
  });
}

class StrapiSingleResponse<T> {
  final T data;

  StrapiSingleResponse({required this.data});
}

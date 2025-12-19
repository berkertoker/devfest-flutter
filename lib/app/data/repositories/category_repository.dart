import '../models/category_model.dart';
import '../models/strapi_response.dart';
import '../providers/strapi_provider.dart';
import '../../core/config/api_config.dart';

class CategoryRepository {
  final StrapiProvider _provider = StrapiProvider();

  Future<StrapiListResponse<Category>> getCategories({
    int page = 1,
    int? pageSize,
    String? locale,
  }) async {
    final params = _provider.buildQueryParams(
      page: page,
      pageSize: pageSize ?? 100, // Categories are usually few
      sort: 'name:asc',
      locale: locale,
    );

    final response = await _provider.get(
      ApiConfig.categories,
      queryParams: params,
    );

    final categories = (response['data'] as List)
        .map((json) => Category.fromJson(json))
        .toList();

    final meta = StrapiMeta.fromJson(response['meta'] ?? {});

    return StrapiListResponse(data: categories, meta: meta);
  }

  Future<Category> getCategory(int id, {String? locale}) async {
    final params = _provider.buildQueryParams(locale: locale);
    final response = await _provider.get(
      '${ApiConfig.categories}/$id',
      queryParams: params,
    );
    return Category.fromJson(response['data']);
  }
}

import '../models/author_model.dart';
import '../models/strapi_response.dart';
import '../providers/strapi_provider.dart';
import '../../core/config/api_config.dart';

class AuthorRepository {
  final StrapiProvider _provider = StrapiProvider();

  Future<StrapiListResponse<Author>> getAuthors({
    int page = 1,
    int? pageSize,
  }) async {
    final params = _provider.buildQueryParams(
      page: page,
      pageSize: pageSize ?? 100,
      populate: ['avatar'],
      sort: 'name:asc',
    );

    final response = await _provider.get(
      ApiConfig.authors,
      queryParams: params,
    );

    final authors = (response['data'] as List)
        .map((json) => Author.fromJson(json))
        .toList();

    final meta = StrapiMeta.fromJson(response['meta'] ?? {});

    return StrapiListResponse(data: authors, meta: meta);
  }

  Future<Author> getAuthor(int id) async {
    final params = _provider.buildQueryParams(populate: ['avatar']);
    final response = await _provider.get(
      '${ApiConfig.authors}/$id',
      queryParams: params,
    );
    return Author.fromJson(response['data']);
  }
}

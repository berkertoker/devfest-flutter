import '../models/post_model.dart';
import '../models/strapi_response.dart';
import '../providers/strapi_provider.dart';
import '../../core/config/api_config.dart';

class PostRepository {
  final StrapiProvider _provider = StrapiProvider();

  Future<StrapiListResponse<Post>> getPosts({
    int page = 1,
    int? pageSize,
    int? categoryId,
    int? authorId,
    String? locale,
  }) async {
    final params = _provider.buildQueryParams(
      page: page,
      pageSize: pageSize ?? ApiConfig.pageSize,
      populate: ['cover', 'author', 'author.avatar', 'category'],
      sort: 'publishedAt:desc',
      locale: locale,
      filters: {
        if (categoryId != null) 'category][id': categoryId,
        if (authorId != null) 'author][id': authorId,
      },
    );

    final response = await _provider.get(ApiConfig.posts, queryParams: params);

    final posts = (response['data'] as List)
        .map((json) => Post.fromJson(json))
        .toList();

    final meta = StrapiMeta.fromJson(response['meta'] ?? {});

    return StrapiListResponse(data: posts, meta: meta);
  }

  Future<Post> getPost(int id, {String? locale}) async {
    final params = _provider.buildQueryParams(
      populate: ['cover', 'author', 'author.avatar', 'category'],
      locale: locale,
    );

    final response = await _provider.get(
      '${ApiConfig.posts}/$id',
      queryParams: params,
    );

    return Post.fromJson(response['data']);
  }

  Future<Post> getPostBySlug(String slug, {String? locale}) async {
    final params = _provider.buildQueryParams(
      populate: ['cover', 'author', 'author.avatar', 'category'],
      locale: locale,
    );
    params['filters[slug][\$eq]'] = slug;

    final response = await _provider.get(ApiConfig.posts, queryParams: params);

    final posts = response['data'] as List;
    if (posts.isEmpty) {
      throw Exception('Post not found');
    }

    return Post.fromJson(posts.first);
  }
}

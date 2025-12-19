import 'author_model.dart';
import 'category_model.dart';

class Post {
  final int id;
  final String title;
  final String slug;
  final String? content;
  final String? excerpt;
  final String? coverUrl;
  final DateTime? publishedAt;
  final Author? author;
  final Category? category;

  Post({
    required this.id,
    required this.title,
    required this.slug,
    this.content,
    this.excerpt,
    this.coverUrl,
    this.publishedAt,
    this.author,
    this.category,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    // Strapi v5 uses flattened format (no 'attributes' wrapper)
    // But also support v4 format for backwards compatibility
    final attributes = json['attributes'] ?? json;

    // Parse cover image - Strapi v5 flattened format
    String? coverUrl;
    final cover = attributes['cover'];
    if (cover != null) {
      // v5 flattened: cover.url directly or cover.data.url
      // v4 format: cover.data.attributes.url
      if (cover is Map) {
        coverUrl = cover['url'] ??
                   cover['data']?['url'] ??
                   cover['data']?['attributes']?['url'];
      }
    }

    // Parse author relation - Strapi v5 flattened format
    Author? author;
    final authorJson = attributes['author'];
    if (authorJson != null) {
      // v5 flattened: author object directly
      // v4 format: author.data object
      if (authorJson is Map) {
        final authorData = authorJson['data'] ?? authorJson;
        if (authorData is Map<String, dynamic> && authorData['id'] != null) {
          author = Author.fromJson(authorData);
        }
      }
    }

    // Parse category relation - Strapi v5 flattened format
    Category? category;
    final categoryJson = attributes['category'];
    if (categoryJson != null) {
      // v5 flattened: category object directly
      // v4 format: category.data object
      if (categoryJson is Map) {
        final categoryData = categoryJson['data'] ?? categoryJson;
        if (categoryData is Map<String, dynamic> && categoryData['id'] != null) {
          category = Category.fromJson(categoryData);
        }
      }
    }

    // Parse publishedAt
    DateTime? publishedAt;
    if (attributes['publishedAt'] != null) {
      publishedAt = DateTime.tryParse(attributes['publishedAt']);
    }

    return Post(
      id: json['id'] ?? 0,
      title: attributes['title'] ?? '',
      slug: attributes['slug'] ?? '',
      content: attributes['content'],
      excerpt: attributes['excerpt'],
      coverUrl: coverUrl,
      publishedAt: publishedAt,
      author: author,
      category: category,
    );
  }
}

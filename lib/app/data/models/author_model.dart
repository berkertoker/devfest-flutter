class Author {
  final int id;
  final String name;
  final String? bio;
  final String? avatarUrl;
  final String? email;

  Author({
    required this.id,
    required this.name,
    this.bio,
    this.avatarUrl,
    this.email,
  });

  factory Author.fromJson(Map<String, dynamic> json) {
    // Strapi v5 uses flattened format (no 'attributes' wrapper)
    final attributes = json['attributes'] ?? json;

    // Parse avatar - Strapi v5 flattened format
    String? avatarUrl;
    final avatar = attributes['avatar'];
    if (avatar != null && avatar is Map) {
      // v5 flattened: avatar.url directly or avatar.data.url
      // v4 format: avatar.data.attributes.url
      avatarUrl = avatar['url'] ??
                  avatar['data']?['url'] ??
                  avatar['data']?['attributes']?['url'];
    }

    return Author(
      id: json['id'] ?? 0,
      name: attributes['name'] ?? '',
      bio: attributes['bio'],
      avatarUrl: avatarUrl,
      email: attributes['email'],
    );
  }
}

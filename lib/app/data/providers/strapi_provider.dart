import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/api_config.dart';

class StrapiProvider {
  final http.Client _client = http.Client();

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse('${ApiConfig.apiUrl}$endpoint').replace(
      queryParameters: queryParams,
    );

    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }

  // Build query params for Strapi v5's query system
  // Supports: pagination, populate (with nested relations), filters, sort, locale
  Map<String, String> buildQueryParams({
    int? page,
    int? pageSize,
    List<String>? populate,
    Map<String, dynamic>? filters,
    String? sort,
    String? locale,
  }) {
    final params = <String, String>{};

    // Locale for i18n
    if (locale != null) {
      params['locale'] = locale;
    }

    // Pagination
    if (page != null) {
      params['pagination[page]'] = page.toString();
    }
    if (pageSize != null) {
      params['pagination[pageSize]'] = pageSize.toString();
    }

    // Populate relations (Strapi v5 syntax)
    // Uses consistent object notation for all populates
    // Simple: populate[cover]=true
    // Nested: populate[author][populate][0]=avatar
    if (populate != null && populate.isNotEmpty) {
      final simplePopulates = <String>[];
      final nestedPopulates = <String, List<String>>{};

      for (final item in populate) {
        if (item.contains('.')) {
          // Nested relation: 'author.avatar' -> author: [avatar]
          final parts = item.split('.');
          final parent = parts[0];
          final child = parts.sublist(1).join('.');
          nestedPopulates.putIfAbsent(parent, () => []).add(child);
        } else {
          simplePopulates.add(item);
        }
      }

      // Add simple populates: populate[cover]=true
      for (final item in simplePopulates) {
        if (!nestedPopulates.containsKey(item)) {
          params['populate[$item]'] = 'true';
        }
      }

      // Add nested populates: populate[author][populate][0]=avatar
      for (final entry in nestedPopulates.entries) {
        final parent = entry.key;
        final children = entry.value;

        for (var i = 0; i < children.length; i++) {
          params['populate[$parent][populate][$i]'] = children[i];
        }
      }
    }

    // Filters (simplified - Strapi uses complex filter syntax)
    if (filters != null) {
      filters.forEach((key, value) {
        params['filters[$key][\$eq]'] = value.toString();
      });
    }

    // Sort
    if (sort != null) {
      params['sort'] = sort;
    }

    return params;
  }
}

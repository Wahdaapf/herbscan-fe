import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../models/article_item.dart';

/// Repository artikel dari backend (`/api/articles`).
class ArticleRepository {
  final Dio _dio;

  ArticleRepository(this._dio);

  Future<List<ArticleItem>> getArticles({
    String? search,
    String? category,
    bool? featured,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final query = <String, dynamic>{
        'limit': limit,
        'offset': offset,
      };
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      if (category != null && category.trim().isNotEmpty) {
        query['category'] = category.trim();
      }
      if (featured != null) {
        query['featured'] = featured;
      }

      final response = await _dio.get('/api/articles', queryParameters: query);
      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data['data'];
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => ArticleItem.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList();
        }
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['detail'] ??
            e.message ??
            'Gagal mengambil artikel dari server.',
      );
    }
  }

  Future<ArticleItem?> getArticle(String id) async {
    try {
      final response = await _dio.get('/api/articles/$id');
      if (response.statusCode == 200 && response.data is Map) {
        return ArticleItem.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw Exception(
        e.response?.data?['detail'] ??
            e.message ??
            'Gagal mengambil detail artikel.',
      );
    }
  }
}

final articleRepositoryProvider = Provider<ArticleRepository>((ref) {
  return ArticleRepository(ref.watch(dioProvider));
});

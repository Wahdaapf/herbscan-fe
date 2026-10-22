import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/herb_item.dart';

class KatalogRepository {
  final Dio _dio;

  KatalogRepository(this._dio);

  /// Mengambil daftar tanaman dari endpoint GET /api/plants
  /// Mendukung query parameter ?search= untuk pencarian dari backend
  Future<List<HerbItem>> getPlants({String? search}) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final response = await _dio.get(
        '/api/plants',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['data'] is List) {
          final List list = data['data'];
          return list
              .map((item) => HerbItem.fromJson(item as Map<String, dynamic>))
              .where((plant) => plant.isHerbal) // Hanya tanaman herbal
              .toList();
        }
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['detail'] ??
            e.message ??
            'Gagal mengambil data katalog dari server.',
      );
    } catch (e) {
      throw Exception('Terjadi kesalahan tidak terduga: $e');
    }
  }

  /// Mengambil detail spesifik tanaman dari GET /api/plants/{class_id}
  Future<HerbItem?> getPlantDetail(String classId) async {
    try {
      final response = await _dio.get('/api/plants/$classId');
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return HerbItem.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['detail'] ??
            e.message ??
            'Gagal mengambil detail tanaman.',
      );
    }
  }
}

/// Provider Riverpod untuk KatalogRepository
final katalogRepositoryProvider = Provider<KatalogRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return KatalogRepository(dio);
});

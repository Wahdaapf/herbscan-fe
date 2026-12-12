import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../models/dashboard_data.dart';

/// Repository data beranda agregat (`GET /api/dashboard`).
class DashboardRepository {
  final Dio _dio;

  DashboardRepository(this._dio);

  Future<DashboardData> getDashboard({
    String? deviceId,
    int recentLimit = 5,
    int popularLimit = 6,
    int articleLimit = 3,
  }) async {
    try {
      final query = <String, dynamic>{
        'recent_limit': recentLimit,
        'popular_limit': popularLimit,
        'article_limit': articleLimit,
      };
      if (deviceId != null && deviceId.trim().isNotEmpty) {
        query['device_id'] = deviceId.trim();
      }

      final response = await _dio.get('/api/dashboard', queryParameters: query);
      if (response.statusCode == 200 && response.data is Map) {
        return DashboardData.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      throw Exception('Respons dashboard tidak valid.');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['detail'] ??
            e.response?.data?['error'] ??
            e.message ??
            'Gagal memuat data beranda.',
      );
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(dioProvider));
});

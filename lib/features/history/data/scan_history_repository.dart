import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../models/history_item.dart';

/// Repository riwayat scan dari backend (`/api/scans`).
class ScanHistoryRepository {
  final Dio _dio;

  ScanHistoryRepository(this._dio);

  /// Mengambil riwayat scan milik satu perangkat.
  Future<List<HistoryItem>> fetchScans({
    required String deviceId,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get(
        '/api/scans',
        queryParameters: {
          'device_id': deviceId,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data['data'];
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => HistoryItem.fromScanJson(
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
            'Gagal mengambil riwayat scan dari server.',
      );
    }
  }

  /// Menghapus satu riwayat scan di server.
  Future<void> deleteScan(String scanId, {required String deviceId}) async {
    try {
      await _dio.delete(
        '/api/scans/$scanId',
        queryParameters: {'device_id': deviceId},
      );
    } on DioException catch (e) {
      // 404 berarti data sudah tidak ada di server; aman dianggap berhasil.
      if (e.response?.statusCode == 404) return;
      throw Exception(
        e.response?.data?['detail'] ??
            e.message ??
            'Gagal menghapus riwayat scan di server.',
      );
    }
  }

  /// Menghapus seluruh riwayat scan milik satu perangkat di server.
  Future<void> deleteAll({required String deviceId}) async {
    try {
      await _dio.delete(
        '/api/scans',
        queryParameters: {'device_id': deviceId},
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['detail'] ??
            e.message ??
            'Gagal menghapus seluruh riwayat scan di server.',
      );
    }
  }
}

final scanHistoryRepositoryProvider =
    Provider<ScanHistoryRepository>((ref) {
  return ScanHistoryRepository(ref.watch(dioProvider));
});

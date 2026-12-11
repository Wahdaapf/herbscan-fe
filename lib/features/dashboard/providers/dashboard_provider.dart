import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/identity/device_id.dart';
import '../data/dashboard_repository.dart';
import '../models/dashboard_data.dart';

/// Data beranda agregat.
///
/// Return `null` saat request gagal (mis. offline) agar UI otomatis memakai
/// fallback lokal: riwayat tersimpan, katalog, dan artikel yang sudah dimuat.
final dashboardProvider = FutureProvider<DashboardData?>((ref) async {
  try {
    final repo = ref.watch(dashboardRepositoryProvider);
    final deviceId = await DeviceIdentity.getOrCreate();
    return await repo.getDashboard(deviceId: deviceId);
  } catch (e) {
    debugPrint('Gagal memuat dashboard agregat, memakai fallback lokal: $e');
    return null;
  }
});

import 'dart:math';

import '../storage/local_storage.dart';

/// Identitas perangkat anonim untuk fitur riwayat scan.
///
/// Backend memakai `device_id` untuk memisahkan riwayat antar perangkat tanpa
/// memerlukan login. ID dibuat sekali, disimpan di SharedPreferences, lalu
/// dipakai ulang pada setiap request scan/history.
class DeviceIdentity {
  DeviceIdentity._();

  static const String _storageKey = 'herbscan_device_id';
  static String? _cached;

  static Future<String> getOrCreate() async {
    if (_cached != null && _cached!.isNotEmpty) return _cached!;

    final saved = await LocalStorage.getString(_storageKey);
    if (saved != null && saved.trim().isNotEmpty) {
      _cached = saved.trim();
      return _cached!;
    }

    final generated = _generateId();
    await LocalStorage.setString(_storageKey, generated);
    _cached = generated;
    return generated;
  }

  static String _generateId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final hex = bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return 'dev_$hex';
  }
}

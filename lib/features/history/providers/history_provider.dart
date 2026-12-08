import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/identity/device_id.dart';
import '../../../core/storage/local_storage.dart';
import '../data/scan_history_repository.dart';
import '../models/history_item.dart';

class HistoryNotifier extends Notifier<List<HistoryItem>> {
  static const String _storageKey = 'scan_history_items';
  static const String _deletedIdsKey = 'scan_history_deleted_ids';
  static const String _clearedAtKey = 'scan_history_cleared_at';

  bool _isLoaded = false;

  @override
  List<HistoryItem> build() {
    _isLoaded = false;
    // Muat riwayat tersimpan dari LocalStorage secara asynchronous
    Future.microtask(() => loadHistory());
    // Default awal kosong
    return const [];
  }

  /// Memuat riwayat lokal lalu menyelaraskan dengan server di belakang layar.
  Future<void> loadHistory() async {
    if (_isLoaded) return;
    try {
      final jsonStr = await LocalStorage.getString(_storageKey);
      if (!ref.mounted) return;
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List decoded = jsonDecode(jsonStr);
        final list = decoded
            .map((item) => HistoryItem.fromJson(item as Map<String, dynamic>))
            .toList();
        state = list;
      } else {
        state = [];
      }
      _isLoaded = true;
    } catch (e) {
      debugPrint('Error loading scan history: $e');
    }

    // Jangan menahan tampilan: sinkronisasi server berjalan di latar belakang.
    if (!ref.mounted) return;
    unawaited(syncFromServer());
  }

  /// Mengambil riwayat dari server dan menggabungkannya dengan data lokal.
  ///
  /// Item yang sudah dihapus pengguna (tombstone) atau berada sebelum waktu
  /// "hapus semua" tidak akan dimunculkan kembali.
  Future<void> syncFromServer() async {
    try {
      final repo = ref.read(scanHistoryRepositoryProvider);
      final deviceId = await DeviceIdentity.getOrCreate();
      if (!ref.mounted) return;
      final serverItems = await repo.fetchScans(deviceId: deviceId);
      if (!ref.mounted) return;
      if (serverItems.isEmpty) return;

      final deletedIds = await _loadDeletedIds();
      final clearedAt = await _loadClearedAt();
      if (!ref.mounted) return;

      final merged = <String, HistoryItem>{
        for (final item in state) item.id: item,
      };

      for (final item in serverItems) {
        if (deletedIds.contains(item.id)) continue;
        if (clearedAt != null && !item.timestamp.isAfter(clearedAt)) continue;
        // Data lokal dipertahankan karena menyimpan imagePath (file asli).
        merged.putIfAbsent(item.id, () => item);
      }

      final list = merged.values.toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      state = list;
      await _saveToStorage(list);
    } catch (e) {
      // Offline / server mati bukan error fatal: riwayat lokal tetap dipakai.
      debugPrint('Gagal sinkronisasi riwayat scan: $e');
    }
  }

  /// Menambahkan hasil scan baru ke posisi teratas
  Future<void> addHistoryItem(HistoryItem item) async {
    _isLoaded = true;
    final updatedList = [item, ...state];
    state = updatedList;
    await _saveToStorage(updatedList);
  }

  /// Menghapus satu item dari riwayat berdasarkan ID
  Future<void> removeHistoryItem(String id) async {
    final updatedList = state.where((item) => item.id != id).toList();
    state = updatedList;
    await _saveToStorage(updatedList);
    await _addDeletedId(id);

    try {
      final repo = ref.read(scanHistoryRepositoryProvider);
      final deviceId = await DeviceIdentity.getOrCreate();
      await repo.deleteScan(id, deviceId: deviceId);
    } catch (e) {
      // Tetap terhapus lokal; tombstone mencegah item muncul lagi saat sync.
      debugPrint('Gagal menghapus scan di server: $e');
    }
  }

  /// Menghapus seluruh riwayat
  Future<void> clearHistory() async {
    state = [];
    await LocalStorage.remove(_storageKey);
    await LocalStorage.setString(
      _clearedAtKey,
      DateTime.now().toUtc().toIso8601String(),
    );
    await LocalStorage.remove(_deletedIdsKey);

    try {
      final repo = ref.read(scanHistoryRepositoryProvider);
      final deviceId = await DeviceIdentity.getOrCreate();
      await repo.deleteAll(deviceId: deviceId);
    } catch (e) {
      debugPrint('Gagal menghapus seluruh scan di server: $e');
    }
  }

  /// Menyimpan daftar riwayat ke LocalStorage
  Future<void> _saveToStorage(List<HistoryItem> list) async {
    try {
      final jsonList = list.map((item) => item.toJson()).toList();
      final jsonStr = jsonEncode(jsonList);
      await LocalStorage.setString(_storageKey, jsonStr);
    } catch (e) {
      debugPrint('Error saving scan history: $e');
    }
  }

  Future<Set<String>> _loadDeletedIds() async {
    try {
      final raw = await LocalStorage.getString(_deletedIdsKey);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toSet();
      }
    } catch (e) {
      debugPrint('Error reading deleted scan ids: $e');
    }
    return {};
  }

  Future<void> _addDeletedId(String id) async {
    final ids = await _loadDeletedIds();
    ids.add(id);
    // Batasi agar penyimpanan tidak terus membesar.
    final trimmed = ids.toList();
    if (trimmed.length > 200) {
      trimmed.removeRange(0, trimmed.length - 200);
    }
    await LocalStorage.setString(_deletedIdsKey, jsonEncode(trimmed));
  }

  Future<DateTime?> _loadClearedAt() async {
    try {
      final raw = await LocalStorage.getString(_clearedAtKey);
      if (raw == null || raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    } catch (e) {
      debugPrint('Error reading scan clear marker: $e');
      return null;
    }
  }
}

/// Provider Riverpod utama untuk Riwayat Pindai
final historyProvider =
    NotifierProvider<HistoryNotifier, List<HistoryItem>>(HistoryNotifier.new);

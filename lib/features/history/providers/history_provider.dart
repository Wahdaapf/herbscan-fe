import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_storage.dart';
import '../models/history_item.dart';

class HistoryNotifier extends Notifier<List<HistoryItem>> {
  static const String _storageKey = 'scan_history_items';

  bool _isLoaded = false;

  @override
  List<HistoryItem> build() {
    _isLoaded = false;
    // Muat riwayat tersimpan dari LocalStorage secara asynchronous
    Future.microtask(() => loadHistory());
    // Default awal kosong
    return const [];
  }

  /// Memuat riwayat lokal dari penyimpanan.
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
  }

  /// Memuat ulang riwayat lokal (dipakai pull-to-refresh).
  Future<void> reloadHistory() async {
    _isLoaded = false;
    await loadHistory();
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
  }

  /// Menghapus seluruh riwayat
  Future<void> clearHistory() async {
    state = [];
    await LocalStorage.remove(_storageKey);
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
}

/// Provider untuk riwayat pemindaian
final historyProvider = NotifierProvider<HistoryNotifier, List<HistoryItem>>(
  HistoryNotifier.new,
);

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/history/data/scan_history_repository.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/history/providers/history_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeScanHistoryRepository extends ScanHistoryRepository {
  _FakeScanHistoryRepository({this.serverItems = const []}) : super(Dio());

  final List<HistoryItem> serverItems;
  final List<String> deletedIds = [];
  bool deleteAllCalled = false;
  String? lastDeviceId;

  @override
  Future<List<HistoryItem>> fetchScans({
    required String deviceId,
    int limit = 50,
  }) async {
    lastDeviceId = deviceId;
    return serverItems;
  }

  @override
  Future<void> deleteScan(String scanId, {required String deviceId}) async {
    deletedIds.add(scanId);
  }

  @override
  Future<void> deleteAll({required String deviceId}) async {
    deleteAllCalled = true;
  }
}

HistoryItem item(
  String id,
  DateTime timestamp, {
  String? imagePath,
  String? imageUrl,
}) {
  return HistoryItem(
    id: id,
    plantName: id,
    latinName: '-',
    accuracy: '90%',
    date: '01 / 01 / 2026',
    timestamp: timestamp,
    imagePath: imagePath,
    imageUrl: imageUrl,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Bungkam log debugPrint yang memang sengaja dipicu oleh skenario error.
  final originalDebugPrint = debugPrint;
  setUp(() => debugPrint = (String? message, {int? wrapWidth}) {});
  tearDown(() => debugPrint = originalDebugPrint);

  ProviderContainer makeContainer(ScanHistoryRepository repo) {
    final container = ProviderContainer(
      overrides: [scanHistoryRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('loadHistory', () {
    test('memuat riwayat dari penyimpanan lokal', () async {
      final local = item('local_1', DateTime(2026, 6, 1));
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([local.toJson()]),
      });
      final repo = _FakeScanHistoryRepository();
      final container = makeContainer(repo);

      await container.read(historyProvider.notifier).loadHistory();

      final state = container.read(historyProvider);
      expect(state.map((e) => e.id), ['local_1']);
    });

    test('data lokal rusak tidak membuat aplikasi crash', () async {
      SharedPreferences.setMockInitialValues({
        'scan_history_items': '{bukan json',
      });
      final container = makeContainer(_FakeScanHistoryRepository());

      await container.read(historyProvider.notifier).loadHistory();

      expect(container.read(historyProvider), isEmpty);
    });
  });

  group('syncFromServer', () {
    test('menggabungkan data server, mempertahankan data lokal, dan '
        'menyaring tombstone serta item sebelum "hapus semua"', () async {
      final local = item(
        'local_1',
        DateTime(2026, 6, 1),
        imagePath: '/tmp/daun.jpg',
      );
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([local.toJson()]),
        'scan_history_deleted_ids': jsonEncode(['gone_1']),
        'scan_history_cleared_at': DateTime.utc(2025, 1, 1).toIso8601String(),
      });
      final repo = _FakeScanHistoryRepository(
        serverItems: [
          item('gone_1', DateTime(2026, 6, 5)),
          item('sebelum_hapus_semua', DateTime(2024, 12, 31)),
          item('local_1', DateTime(2026, 6, 1), imageUrl: 'http://x/lama.jpg'),
          item('server_1', DateTime(2026, 6, 2)),
          item('server_2', DateTime(2026, 6, 3)),
        ],
      );
      final container = makeContainer(repo);
      final notifier = container.read(historyProvider.notifier);

      await notifier.loadHistory();
      await notifier.syncFromServer();

      final state = container.read(historyProvider);
      expect(state.map((e) => e.id), ['server_2', 'server_1', 'local_1']);
      // Data lokal menang agar imagePath asli tidak hilang.
      final lokal = state.firstWhere((e) => e.id == 'local_1');
      expect(lokal.imagePath, '/tmp/daun.jpg');
      expect(lokal.imageUrl, isNull);
      expect(repo.lastDeviceId, startsWith('dev_'));
    });

    test(
      'tidak melakukan apa pun bila server tidak mengembalikan data',
      () async {
        final local = item('local_1', DateTime(2026, 6, 1));
        SharedPreferences.setMockInitialValues({
          'scan_history_items': jsonEncode([local.toJson()]),
        });
        final container = makeContainer(_FakeScanHistoryRepository());
        final notifier = container.read(historyProvider.notifier);

        await notifier.loadHistory();
        await notifier.syncFromServer();

        expect(container.read(historyProvider).map((e) => e.id), ['local_1']);
      },
    );
  });

  group('addHistoryItem', () {
    test('menambahkan item baru di posisi teratas dan menyimpannya', () async {
      final lama = item('lama', DateTime(2026, 1, 1));
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([lama.toJson()]),
      });
      final container = makeContainer(_FakeScanHistoryRepository());
      final notifier = container.read(historyProvider.notifier);
      await notifier.loadHistory();

      final baru = item('baru', DateTime(2026, 6, 1));
      await notifier.addHistoryItem(baru);

      expect(container.read(historyProvider).map((e) => e.id), [
        'baru',
        'lama',
      ]);

      final prefs = await SharedPreferences.getInstance();
      final tersimpan =
          jsonDecode(prefs.getString('scan_history_items')!) as List;
      expect(tersimpan.map((e) => e['id']), ['baru', 'lama']);
    });
  });

  group('removeHistoryItem', () {
    test('menghapus lokal, menulis tombstone, dan memanggil server', () async {
      final lokal = item('lokal_1', DateTime(2026, 1, 1));
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([lokal.toJson()]),
      });
      final repo = _FakeScanHistoryRepository();
      final container = makeContainer(repo);
      final notifier = container.read(historyProvider.notifier);
      await notifier.loadHistory();

      await notifier.removeHistoryItem('lokal_1');

      expect(container.read(historyProvider), isEmpty);
      expect(repo.deletedIds, ['lokal_1']);

      final prefs = await SharedPreferences.getInstance();
      expect(
        jsonDecode(prefs.getString('scan_history_deleted_ids')!),
        contains('lokal_1'),
      );
      expect(prefs.getString('scan_history_items'), '[]');
    });
  });

  group('clearHistory', () {
    test('mengosongkan state, storage, dan menghapus di server', () async {
      final lokal = item('lokal_1', DateTime(2026, 1, 1));
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([lokal.toJson()]),
      });
      final repo = _FakeScanHistoryRepository();
      final container = makeContainer(repo);
      final notifier = container.read(historyProvider.notifier);
      await notifier.loadHistory();

      await notifier.clearHistory();

      expect(container.read(historyProvider), isEmpty);
      expect(repo.deleteAllCalled, isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('scan_history_items'), isNull);
      expect(prefs.getString('scan_history_deleted_ids'), isNull);
      expect(prefs.getString('scan_history_cleared_at'), isNotNull);
    });
  });
}

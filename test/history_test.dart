import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:herbscan/features/history/data/scan_history_repository.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/history/providers/history_provider.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Repository palsu agar test tidak memanggil jaringan sungguhan saat
/// `syncFromServer` berjalan di latar belakang.
class _FakeScanHistoryRepository extends ScanHistoryRepository {
  _FakeScanHistoryRepository() : super(Dio());

  @override
  Future<List<HistoryItem>> fetchScans({
    required String deviceId,
    int limit = 50,
  }) async => const [];

  @override
  Future<void> deleteScan(String scanId, {required String deviceId}) async {}

  @override
  Future<void> deleteAll({required String deviceId}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HistoryItem Model Tests', () {
    test('toJson and fromJson serialize properly', () {
      final item = HistoryItem(
        id: 'test_1',
        plantName: 'Daun Kemangi',
        latinName: 'Ocimum basilicum L.',
        accuracy: '92%',
        date: '26 / 10 / 2026',
        timestamp: DateTime(2026, 10, 26, 12, 0),
        benefits: ['Antioksidan', 'Imunitas'],
      );

      final json = item.toJson();
      final fromJson = HistoryItem.fromJson(json);

      expect(fromJson.id, 'test_1');
      expect(fromJson.plantName, 'Daun Kemangi');
      expect(fromJson.latinName, 'Ocimum basilicum L.');
      expect(fromJson.accuracy, '92%');
      expect(fromJson.date, '26 / 10 / 2026');
      expect(fromJson.benefits, ['Antioksidan', 'Imunitas']);
    });

    test('fromScanJson membaca khasiat dan deskripsi dari API', () {
      final item = HistoryItem.fromScanJson({
        'id': 'scan_server_1',
        'plant_name': 'Jahe',
        'latin_name': 'Zingiber officinale',
        'confidence_percent': 87.5,
        'created_at': '2026-12-09T10:00:00Z',
        'image_url': 'http://127.0.0.1:8000/uploads/jahe.jpg',
        'benefits': [
          'Meredakan mual dan masuk angin',
          {'name': 'Menghangatkan tubuh'},
        ],
        'description': 'Jahe adalah tanaman rimpang yang populer.',
      });

      expect(item.id, 'scan_server_1');
      expect(item.plantName, 'Jahe');
      expect(item.accuracy, '88%');
      expect(item.benefits, [
        'Meredakan mual dan masuk angin',
        'Menghangatkan tubuh',
      ]);
      expect(item.description, 'Jahe adalah tanaman rimpang yang populer.');
    });
  });

  group('HistoryNotifier State Tests', () {
    test('memuat riwayat tersimpan lalu menambah item baru di atas', () async {
      final stored = [
        HistoryItem(
          id: 'old_1',
          plantName: 'Daun Kemangi',
          latinName: 'Ocimum basilicum L.',
          accuracy: '92%',
          date: '26 / 10 / 2026',
          timestamp: DateTime(2026, 10, 26, 12, 0),
          benefits: const ['Antioksidan'],
        ),
        HistoryItem(
          id: 'old_2',
          plantName: 'Daun Kumis Kucing',
          latinName: 'Orthosiphon aristatus',
          accuracy: '88%',
          date: '25 / 10 / 2026',
          timestamp: DateTime(2026, 10, 25, 12, 0),
          benefits: const ['Kesehatan ginjal'],
        ),
      ];
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode(
          stored.map((item) => item.toJson()).toList(),
        ),
      });

      final container = ProviderContainer(
        overrides: [
          scanHistoryRepositoryProvider.overrideWithValue(
            _FakeScanHistoryRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(historyProvider.notifier);
      await notifier.loadHistory();

      final initialItems = container.read(historyProvider);
      expect(initialItems.length, 2);
      expect(initialItems[0].plantName, 'Daun Kemangi');
      expect(initialItems[1].plantName, 'Daun Kumis Kucing');

      // Home page take(2) menampilkan tepat 2 item.
      final homeItems = initialItems.take(2).toList();
      expect(homeItems.length, 2);

      final newItem = HistoryItem(
        id: 'new_scan_999',
        plantName: 'Daun Kelor',
        latinName: 'Moringa oleifera',
        accuracy: '98%',
        date: '26 / 10 / 2026',
        timestamp: DateTime.now(),
        benefits: const ['Superfood', 'Antioksidan'],
      );

      await notifier.addHistoryItem(newItem);

      final updatedItems = container.read(historyProvider);
      expect(updatedItems.length, initialItems.length + 1);
      expect(updatedItems.first.id, 'new_scan_999');
      expect(updatedItems.first.plantName, 'Daun Kelor');

      // Item baru berada di atas, diikuti item pertama sebelumnya.
      final updatedHomeItems = updatedItems.take(2).toList();
      expect(updatedHomeItems.length, 2);
      expect(updatedHomeItems[0].plantName, 'Daun Kelor');
      expect(updatedHomeItems[1].plantName, 'Daun Kemangi');
    });
  });
}

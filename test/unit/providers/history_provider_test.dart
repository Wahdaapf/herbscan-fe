import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/history/providers/history_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  ProviderContainer makeContainer() {
    final container = ProviderContainer();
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
      final container = makeContainer();

      await container.read(historyProvider.notifier).loadHistory();

      final state = container.read(historyProvider);
      expect(state.map((e) => e.id), ['local_1']);
    });

    test('data lokal rusak tidak membuat aplikasi crash', () async {
      SharedPreferences.setMockInitialValues({
        'scan_history_items': '{bukan json',
      });
      final container = makeContainer();

      await container.read(historyProvider.notifier).loadHistory();

      expect(container.read(historyProvider), isEmpty);
    });
  });

  group('addHistoryItem', () {
    test('menambahkan item baru di posisi teratas dan menyimpannya', () async {
      final lama = item('lama', DateTime(2026, 1, 1));
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([lama.toJson()]),
      });
      final container = makeContainer();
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
    test('menghapus item dari state dan penyimpanan lokal', () async {
      final lokal = item('lokal_1', DateTime(2026, 1, 1));
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([lokal.toJson()]),
      });
      final container = makeContainer();
      final notifier = container.read(historyProvider.notifier);
      await notifier.loadHistory();

      await notifier.removeHistoryItem('lokal_1');

      expect(container.read(historyProvider), isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('scan_history_items'), '[]');
    });
  });

  group('clearHistory', () {
    test('mengosongkan state dan penyimpanan lokal', () async {
      final lokal = item('lokal_1', DateTime(2026, 1, 1));
      SharedPreferences.setMockInitialValues({
        'scan_history_items': jsonEncode([lokal.toJson()]),
      });
      final container = makeContainer();
      final notifier = container.read(historyProvider.notifier);
      await notifier.loadHistory();

      await notifier.clearHistory();

      expect(container.read(historyProvider), isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('scan_history_items'), isNull);
    });
  });
}

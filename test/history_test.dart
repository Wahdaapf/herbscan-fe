import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/history/providers/history_provider.dart';

import 'package:shared_preferences/shared_preferences.dart';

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
  });

  group('HistoryNotifier State Tests', () {
    test('Initial state contains mock items and adding prepends to top', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialItems = container.read(historyProvider);
      expect(initialItems.length, greaterThanOrEqualTo(2));
      expect(initialItems[0].plantName, 'Daun Kemangi');
      expect(initialItems[1].plantName, 'Daun Kumis Kucing');

      // Verify that Home page take(2) shows exactly 2 items
      final homeItems = initialItems.take(2).toList();
      expect(homeItems.length, 2);

      // Add a newly scanned item
      final newItem = HistoryItem(
        id: 'new_scan_999',
        plantName: 'Daun Kelor',
        latinName: 'Moringa oleifera',
        accuracy: '98%',
        date: '26 / 10 / 2026',
        timestamp: DateTime.now(),
        benefits: ['Superfood', 'Antioksidan'],
      );

      await container.read(historyProvider.notifier).addHistoryItem(newItem);

      final updatedItems = container.read(historyProvider);
      expect(updatedItems.length, initialItems.length + 1);
      expect(updatedItems.first.id, 'new_scan_999');
      expect(updatedItems.first.plantName, 'Daun Kelor');

      // Home page take(2) should now show the new scan and previous 1st item
      final updatedHomeItems = updatedItems.take(2).toList();
      expect(updatedHomeItems.length, 2);
      expect(updatedHomeItems[0].plantName, 'Daun Kelor');
      expect(updatedHomeItems[1].plantName, 'Daun Kemangi');
    });
  });
}

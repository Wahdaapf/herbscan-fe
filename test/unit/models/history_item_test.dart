import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/history/models/history_item.dart';

void main() {
  group('HistoryItem.toJson / fromJson', () {
    test('round-trip mempertahankan seluruh field', () {
      final asli = HistoryItem(
        id: 'h1',
        plantName: 'Daun Kemangi',
        latinName: 'Ocimum basilicum L.',
        accuracy: '92%',
        date: '26 / 10 / 2026',
        timestamp: DateTime(2026, 10, 26, 12, 30),
        imagePath: '/tmp/kemangi.jpg',
        imageUrl: 'http://api.test/uploads/kemangi.jpg',
        benefits: const ['Antioksidan', 'Imunitas'],
        description: 'Kemangi harum.',
      );

      final hasil = HistoryItem.fromJson(asli.toJson());

      expect(hasil.id, asli.id);
      expect(hasil.plantName, asli.plantName);
      expect(hasil.latinName, asli.latinName);
      expect(hasil.accuracy, asli.accuracy);
      expect(hasil.date, asli.date);
      expect(hasil.timestamp, asli.timestamp);
      expect(hasil.imagePath, asli.imagePath);
      expect(hasil.imageUrl, asli.imageUrl);
      expect(hasil.benefits, asli.benefits);
      expect(hasil.description, asli.description);
    });

    test('payload kosong memakai nilai default yang aman', () {
      final item = HistoryItem.fromJson(const <String, dynamic>{});

      expect(item.id, '');
      expect(item.plantName, '');
      expect(item.latinName, '');
      expect(item.accuracy, '90%');
      expect(item.date, '');
      expect(item.benefits, isEmpty);
      expect(item.imagePath, isNull);
      expect(item.imageUrl, isNull);
      expect(
        item.timestamp.difference(DateTime.now()).inMinutes.abs(),
        lessThan(1),
      );
    });

    test('timestamp tidak valid diganti waktu sekarang', () {
      final item = HistoryItem.fromJson(const {'timestamp': 'bukan-tanggal'});

      expect(
        item.timestamp.difference(DateTime.now()).inMinutes.abs(),
        lessThan(1),
      );
    });

    test('benefits non-list diabaikan', () {
      final item = HistoryItem.fromJson(const {'benefits': 'Antioksidan'});

      expect(item.benefits, isEmpty);
    });
  });

  group('HistoryItem.fromScanJson', () {
    test('memetakan payload backend lengkap', () {
      final timestamp = DateTime(2026, 12, 9, 10, 30);
      final item = HistoryItem.fromScanJson({
        'id': 'scan_1',
        'plant_name': 'Jahe',
        'latin_name': 'Zingiber officinale',
        'confidence': 0.876,
        'created_at': timestamp.toIso8601String(),
        'image_url': 'http://api.test/uploads/jahe.jpg',
        'benefits': [
          'Meredakan mual',
          {'name': ' Menghangatkan tubuh '},
          {'name': '   '},
          '',
        ],
        'description': 'Jahe adalah tanaman rimpang.',
      });

      expect(item.id, 'scan_1');
      expect(item.plantName, 'Jahe');
      expect(item.latinName, 'Zingiber officinale');
      expect(item.accuracy, '88%');
      expect(item.date, '09 / 12 / 2026');
      expect(item.timestamp, timestamp);
      expect(item.imageUrl, 'http://api.test/uploads/jahe.jpg');
      expect(item.benefits, ['Meredakan mual', 'Menghangatkan tubuh']);
      expect(item.description, 'Jahe adalah tanaman rimpang.');
      expect(item.imagePath, isNull);
    });

    test('confidence_percent dipakai lebih dulu dan dibulatkan', () {
      final item = HistoryItem.fromScanJson({
        'id': 'scan_2',
        'plant_name': 'Kunyit',
        'confidence': 0.99,
        'confidence_percent': 87.5,
      });

      expect(item.accuracy, '88%');
    });

    test('confidence_percent non-num diparse lewat confidence', () {
      final item = HistoryItem.fromScanJson({
        'id': 'scan_3',
        'plant_name': 'Kunyit',
        'confidence': 0.5,
        'confidence_percent': '95',
      });

      expect(item.accuracy, '50%');
    });

    test('confidence kosong menjadi 0%', () {
      final item = HistoryItem.fromScanJson({
        'id': 'scan_4',
        'plant_name': 'Temulawak',
      });

      expect(item.accuracy, '0%');
    });

    test('latin_name kosong menjadi tanda hubung', () {
      final item = HistoryItem.fromScanJson({
        'id': 'scan_5',
        'plant_name': 'Temulawak',
      });

      expect(item.latinName, '-');
    });

    test('created_at tidak valid diganti waktu sekarang', () {
      final item = HistoryItem.fromScanJson({
        'id': 'scan_6',
        'created_at': 'kemarin',
      });

      expect(
        item.timestamp.difference(DateTime.now()).inMinutes.abs(),
        lessThan(1),
      );
      expect(item.date, isNot(isEmpty));
    });
  });

  group('HistoryItem.copyWith', () {
    test('mengubah sebagian field tanpa mengubah sisanya', () {
      final asli = HistoryItem(
        id: 'a',
        plantName: 'Jahe',
        latinName: 'Zingiber',
        accuracy: '90%',
        date: '01 / 01 / 2026',
        timestamp: DateTime(2026, 1, 1),
        benefits: const ['Hangat'],
      );

      final hasil = asli.copyWith(
        accuracy: '99%',
        benefits: const ['Hangat', 'Imun'],
      );

      expect(hasil.id, 'a');
      expect(hasil.plantName, 'Jahe');
      expect(hasil.accuracy, '99%');
      expect(hasil.benefits, ['Hangat', 'Imun']);
      expect(asli.accuracy, '90%');
    });
  });
}

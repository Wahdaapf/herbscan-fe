import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:herbscan/features/scan/data/scan_repository.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUpAll(initTestEnv);

  group('ScanClassificationResult.fromJson', () {
    test('memparsing hasil klasifikasi lengkap', () {
      final result = ScanClassificationResult.fromJson({
        'class_id': 'jahe',
        'name': 'Jahe',
        'latin_name': 'Zingiber officinale',
        'family': 'Zingiberaceae',
        'description': 'Rimpang hangat.',
        'tag': ['hangat'],
        'benefit': [
          {'icon': 'fire', 'name': 'Menghangatkan', 'description': '-'},
        ],
        'image_url': 'http://api.test/uploads/jahe.jpg',
        'confidence': 0.91,
        'confidence_percent': 91,
        'confidence_level': 'high',
        'is_herbal': true,
        'is_real_model': true,
        'note': 'Catatan',
        'scan_id': 'scan_9',
      });

      expect(result.classId, 'jahe');
      expect(result.plantName, 'Jahe');
      expect(result.latinName, 'Zingiber officinale');
      expect(result.family, 'Zingiberaceae');
      expect(result.description, 'Rimpang hangat.');
      expect(result.tags, ['hangat']);
      expect(result.benefitNames, ['Menghangatkan']);
      expect(result.imageUrl, 'http://api.test/uploads/jahe.jpg');
      expect(result.confidence, closeTo(0.91, 1e-9));
      expect(result.confidencePercent, 91);
      expect(result.confidenceLevel, 'high');
      expect(result.isHerbal, isTrue);
      expect(result.isRealModel, isTrue);
      expect(result.note, 'Catatan');
      expect(result.scanId, 'scan_9');
      expect(result.accuracyLabel, '91%');
      expect(result.herbItem.id, 'jahe');
    });

    test(
      'menghitung confidence_percent dari confidence bila tidak dikirim',
      () {
        final result = ScanClassificationResult.fromJson({
          'class_id': 'kunyit',
          'name': 'Kunyit',
          'confidence': 0.923,
        });

        expect(result.confidencePercent, 92);
        expect(result.accuracyLabel, '92%');
        expect(result.confidenceLevel, 'high');
        expect(result.isRealModel, isFalse);
        expect(result.isHerbal, isTrue);
      },
    );

    test('confidence_percent berupa string tetap diparse', () {
      final result = ScanClassificationResult.fromJson({
        'class_id': 'kunyit',
        'name': 'Kunyit',
        'confidence': 0.5,
        'confidence_percent': '95',
      });

      expect(result.confidencePercent, 95);
    });

    test('is_real_model berupa string "true" dianggap true', () {
      final result = ScanClassificationResult.fromJson({
        'class_id': 'kunyit',
        'name': 'Kunyit',
        'is_real_model': 'TRUE',
      });

      expect(result.isRealModel, isTrue);
    });

    test('memakai imageUrl turunan bila image_url tidak ada', () {
      final result = ScanClassificationResult.fromJson({
        'class_id': 'kunyit',
        'name': 'Kunyit',
      });

      expect(result.imageUrl, '$testBaseUrl/static/plants/kunyit.jpeg');
    });

    test('default aman untuk payload minimal', () {
      final result = ScanClassificationResult.fromJson(
        const <String, dynamic>{},
      );

      expect(result.classId, '');
      expect(result.plantName, '');
      expect(result.confidence, 0);
      expect(result.confidencePercent, 0);
      expect(result.accuracyLabel, '0%');
      expect(result.tags, isEmpty);
      expect(result.benefits, isEmpty);
      expect(result.recommendation, isNull);
      expect(result.herbItem, isA<HerbItem>());
    });
  });
}

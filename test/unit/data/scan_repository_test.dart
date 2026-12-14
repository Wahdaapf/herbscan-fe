import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/scan/data/scan_repository.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUpAll(initTestEnv);

  late FakeHttpClientAdapter adapter;
  late ScanRepository repository;

  setUp(() {
    adapter = FakeHttpClientAdapter();
    repository = ScanRepository(buildDio(adapter));
  });

  Map<String, dynamic> successPayload() {
    return {
      'class_id': 'jahe',
      'name': 'Jahe',
      'latin_name': 'Zingiber officinale',
      'image_url': 'http://api.test/uploads/jahe.jpg',
      'confidence': 0.91,
      'confidence_percent': 91,
      'confidence_level': 'high',
      'is_herbal': true,
      'scan_id': 'scan_9',
    };
  }

  group('classifyLeaf', () {
    test('mengirim multipart dan memparsing hasil klasifikasi', () async {
      adapter.handler = (options, body) => jsonResponse(successPayload());

      final result = await repository.classifyLeaf(
        imageBytes: Uint8List.fromList([1, 2, 3, 4]),
        fileName: 'daun-jahe.jpg',
      );

      expect(adapter.lastRequest.method, 'POST');
      expect(adapter.lastRequest.path, '/api/classify');
      expect(adapter.lastBody, contains('name="image"'));
      expect(adapter.lastBody, contains('filename="daun-jahe.jpg"'));
      expect(result.classId, 'jahe');
      expect(result.plantName, 'Jahe');
      expect(result.accuracyLabel, '91%');
      expect(result.scanId, 'scan_9');
    });

    test('menolak bila data gambar tidak ada', () async {
      await expectLater(
        repository.classifyLeaf(),
        throwsA(
          predicate(
            (e) => e is Exception && e.toString().contains('tidak valid'),
          ),
        ),
      );
    });

    test('meneruskan pesan error dari body 400', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'error': 'Daun tidak dikenali'}, statusCode: 400);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          predicate(
            (e) =>
                e is Exception && e.toString().contains('Daun tidak dikenali'),
          ),
        ),
      );
    });

    test('rate limit 429 tetap menjadi Exception dengan pesan backend',
        () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Too many requests'}, statusCode: 429);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          predicate(
            (e) =>
                e is Exception && e.toString().contains('Too many requests'),
          ),
        ),
      );
    });
  });
}

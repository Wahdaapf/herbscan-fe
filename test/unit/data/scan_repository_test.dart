import 'dart:typed_data';

import 'package:dio/dio.dart';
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

  Map<String, dynamic> successPayload({
    String scanId = 'scan_9',
    num confidence = 0.91,
    num confidencePercent = 91,
  }) {
    return {
      'class_id': 'jahe',
      'name': 'Jahe',
      'latin_name': 'Zingiber officinale',
      'image_url': 'http://api.test/uploads/jahe.jpg',
      'confidence': confidence,
      'confidence_percent': confidencePercent,
      'confidence_level': 'high',
      'is_herbal': true,
      'is_real_model': true,
      'scan_id': scanId,
    };
  }

  group('classifyLeaf sukses', () {
    test('mengirim multipart dan memparsing hasil klasifikasi', () async {
      adapter.handler = (options, body) => jsonResponse(successPayload());

      final result = await repository.classifyLeaf(
        imageBytes: Uint8List.fromList([1, 2, 3, 4]),
        fileName: 'daun-jahe.jpg',
        deviceId: 'dev_123',
      );

      expect(adapter.lastRequest.method, 'POST');
      expect(adapter.lastRequest.path, '/api/classify');
      expect(adapter.lastBody, contains('name="image"'));
      expect(adapter.lastBody, contains('filename="daun-jahe.jpg"'));
      expect(adapter.lastBody, contains('name="device_id"'));
      expect(adapter.lastBody, contains('dev_123'));

      expect(result.classId, 'jahe');
      expect(result.plantName, 'Jahe');
      expect(result.accuracyLabel, '91%');
      expect(result.isRealModel, isTrue);
      expect(result.scanId, 'scan_9');
      expect(result.imageUrl, 'http://api.test/uploads/jahe.jpg');
    });

    test('tidak mengirim device_id bila kosong', () async {
      adapter.handler = (options, body) => jsonResponse(successPayload());

      await repository.classifyLeaf(
        imageBytes: Uint8List.fromList([1]),
        fileName: 'daun.jpg',
      );

      expect(adapter.lastBody, isNot(contains('name="device_id"')));
    });

    test(
      'membersihkan nama file yang mengandung karakter tidak aman',
      () async {
        adapter.handler = (options, body) => jsonResponse(successPayload());

        await repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'foto daun!.png',
        );

        expect(adapter.lastBody, contains('filename="foto_daun_.png"'));
      },
    );

    test('menambahkan ekstensi .jpg bila nama file tanpa ekstensi', () async {
      adapter.handler = (options, body) => jsonResponse(successPayload());

      await repository.classifyLeaf(
        imageBytes: Uint8List.fromList([1]),
        fileName: 'daun',
      );

      expect(adapter.lastBody, contains('filename="daun.jpg"'));
    });
  });

  group('classifyLeaf gagal', () {
    test('menolak bila data gambar tidak ada', () async {
      await expectLater(
        repository.classifyLeaf(),
        throwsA(
          isA<ScanException>()
              .having((e) => e.kind, 'kind', ScanErrorKind.invalid)
              .having((e) => e.message, 'message', contains('tidak valid')),
        ),
      );
    });

    test('rate limit (429) dipetakan ke rateLimit', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Too many requests'}, statusCode: 429);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          isA<ScanException>()
              .having((e) => e.kind, 'kind', ScanErrorKind.rateLimit)
              .having((e) => e.message, 'message', contains('10 pemindaian')),
        ),
      );
    });

    test('payload terlalu besar (413) memakai pesan backend', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Gambar terlalu besar'}, statusCode: 413);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          isA<ScanException>()
              .having((e) => e.kind, 'kind', ScanErrorKind.invalid)
              .having((e) => e.message, 'message', 'Gambar terlalu besar'),
        ),
      );
    });

    test('error server 5xx dipetakan ke server', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Internal error'}, statusCode: 500);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          isA<ScanException>()
              .having((e) => e.kind, 'kind', ScanErrorKind.server)
              .having((e) => e.message, 'message', contains('Server sedang')),
        ),
      );
    });

    test('timeout dipetakan ke timeout', () async {
      adapter.handler = (options, body) =>
          throw dioError(options, DioExceptionType.receiveTimeout);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          isA<ScanException>()
              .having((e) => e.kind, 'kind', ScanErrorKind.timeout)
              .having((e) => e.message, 'message', contains('terlalu lama')),
        ),
      );
    });

    test('koneksi gagal dipetakan ke offline', () async {
      adapter.handler = (options, body) =>
          throw dioError(options, DioExceptionType.connectionError);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          isA<ScanException>()
              .having((e) => e.kind, 'kind', ScanErrorKind.offline)
              .having(
                (e) => e.message,
                'message',
                contains('Tidak dapat terhubung'),
              ),
        ),
      );
    });

    test(
      'response 200 dengan body bukan objek dianggap gagal server',
      () async {
        adapter.handler = (options, body) => jsonResponse(<dynamic>[]);

        await expectLater(
          repository.classifyLeaf(
            imageBytes: Uint8List.fromList([1]),
            fileName: 'daun.jpg',
          ),
          throwsA(
            isA<ScanException>()
                .having((e) => e.kind, 'kind', ScanErrorKind.server)
                .having(
                  (e) => e.message,
                  'message',
                  contains('Gagal mengklasifikasikan'),
                ),
          ),
        );
      },
    );

    test('meneruskan pesan error dari body 400', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'error': 'Daun tidak dikenali'}, statusCode: 400);

      await expectLater(
        repository.classifyLeaf(
          imageBytes: Uint8List.fromList([1]),
          fileName: 'daun.jpg',
        ),
        throwsA(
          isA<ScanException>().having(
            (e) => e.message,
            'message',
            'Daun tidak dikenali',
          ),
        ),
      );
    });
  });
}

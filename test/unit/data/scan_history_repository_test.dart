import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/history/data/scan_history_repository.dart';

import '../helpers/test_helpers.dart';

Map<String, dynamic> scanJson({
  String id = 'scan_1',
  String plantName = 'Jahe',
  num confidencePercent = 90,
}) {
  return {
    'id': id,
    'plant_name': plantName,
    'latin_name': 'Zingiber officinale',
    'confidence_percent': confidencePercent,
    'created_at': '2026-12-09T10:00:00Z',
    'image_url': 'http://api.test/uploads/jahe.jpg',
  };
}

void main() {
  late FakeHttpClientAdapter adapter;
  late ScanHistoryRepository repository;

  setUp(() {
    adapter = FakeHttpClientAdapter();
    repository = ScanHistoryRepository(buildDio(adapter));
  });

  group('fetchScans', () {
    test('mengirim device_id dan limit lalu memparsing hasil', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [scanJson()],
      });

      final items = await repository.fetchScans(deviceId: 'dev_1', limit: 10);

      expect(adapter.lastRequest.method, 'GET');
      expect(adapter.lastRequest.path, '/api/scans');
      expect(adapter.lastRequest.queryParameters, {
        'device_id': 'dev_1',
        'limit': 10,
      });
      expect(items.single.id, 'scan_1');
      expect(items.single.plantName, 'Jahe');
      expect(items.single.accuracy, '90%');
    });

    test('menyaring entri yang bukan objek', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [scanJson(id: 'a'), 'rusak', 5],
      });

      final items = await repository.fetchScans(deviceId: 'dev_1');

      expect(items.map((e) => e.id), ['a']);
    });

    test('mengembalikan list kosong bila data bukan list', () async {
      adapter.handler = (options, body) => jsonResponse({'data': null});

      final items = await repository.fetchScans(deviceId: 'dev_1');

      expect(items, isEmpty);
    });

    test('meneruskan pesan detail saat gagal', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Riwayat gagal dimuat'}, statusCode: 500);

      await expectLater(
        repository.fetchScans(deviceId: 'dev_1'),
        throwsA(
          predicate(
            (e) =>
                e is Exception && e.toString().contains('Riwayat gagal dimuat'),
          ),
        ),
      );
    });
  });

  group('deleteScan', () {
    test('mengirim DELETE dengan device_id', () async {
      adapter.handler = (options, body) => jsonResponse({'ok': true});

      await repository.deleteScan('scan_1', deviceId: 'dev_1');

      expect(adapter.lastRequest.method, 'DELETE');
      expect(adapter.lastRequest.path, '/api/scans/scan_1');
      expect(adapter.lastRequest.queryParameters, {'device_id': 'dev_1'});
    });

    test('404 dianggap berhasil karena data sudah tidak ada', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Not found'}, statusCode: 404);

      await expectLater(
        repository.deleteScan('scan_1', deviceId: 'dev_1'),
        completes,
      );
    });

    test('melempar Exception untuk kegagalan lain', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Gagal hapus'}, statusCode: 500);

      await expectLater(
        repository.deleteScan('scan_1', deviceId: 'dev_1'),
        throwsA(
          predicate(
            (e) => e is Exception && e.toString().contains('Gagal hapus'),
          ),
        ),
      );
    });
  });

  group('deleteAll', () {
    test('mengirim DELETE ke /api/scans dengan device_id', () async {
      adapter.handler = (options, body) => jsonResponse({'ok': true});

      await repository.deleteAll(deviceId: 'dev_1');

      expect(adapter.lastRequest.method, 'DELETE');
      expect(adapter.lastRequest.path, '/api/scans');
      expect(adapter.lastRequest.queryParameters, {'device_id': 'dev_1'});
    });

    test('melempar Exception saat gagal', () async {
      adapter.handler = (options, body) => throw dioError(
        options,
        DioExceptionType.connectionError,
        message: 'Offline',
      );

      await expectLater(
        repository.deleteAll(deviceId: 'dev_1'),
        throwsA(
          predicate((e) => e is Exception && e.toString().contains('Offline')),
        ),
      );
    });
  });
}

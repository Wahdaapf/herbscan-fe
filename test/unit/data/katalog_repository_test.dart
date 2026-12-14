import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/katalog/data/katalog_repository.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUpAll(initTestEnv);

  late FakeHttpClientAdapter adapter;
  late KatalogRepository repository;

  setUp(() {
    adapter = FakeHttpClientAdapter();
    repository = KatalogRepository(buildDio(adapter));
  });

  group('getPlants', () {
    test('mengirim query search yang sudah di-trim', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [herbJson(id: 'jahe', name: 'Jahe')],
      });

      final items = await repository.getPlants(search: '  jahe  ');

      expect(adapter.lastRequest.method, 'GET');
      expect(adapter.lastRequest.path, '/api/plants');
      expect(adapter.lastRequest.queryParameters, {'search': 'jahe'});
      expect(items.map((e) => e.id), ['jahe']);
    });

    test('tidak mengirim query bila search kosong', () async {
      adapter.handler = (options, body) => jsonResponse({'data': <dynamic>[]});

      await repository.getPlants(search: '   ');

      expect(adapter.lastRequest.queryParameters, isEmpty);
    });

    test('menyaring tanaman bukan herbal', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [
          herbJson(id: 'jahe', name: 'Jahe'),
          herbJson(
            id: 'bukan_herbal',
            name: 'Rumput',
            kategoriId: 'bukan_herbal',
          ),
        ],
      });

      final items = await repository.getPlants();

      expect(items.map((e) => e.id), ['jahe']);
    });

    test('mengembalikan list kosong bila format data tidak sesuai', () async {
      adapter.handler = (options, body) => jsonResponse(<dynamic>[]);

      final items = await repository.getPlants();

      expect(items, isEmpty);
    });

    test('meneruskan pesan detail dari backend saat gagal', () async {
      adapter.handler = (options, body) => jsonResponse({
        'detail': 'Server katalog sedang down',
      }, statusCode: 500);

      await expectLater(
        repository.getPlants(),
        throwsA(
          predicate(
            (e) =>
                e is Exception &&
                e.toString().contains('Server katalog sedang down'),
          ),
        ),
      );
    });

    test('mengubah error koneksi menjadi Exception dengan pesan', () async {
      adapter.handler = (options, body) => throw dioError(
        options,
        DioExceptionType.connectionError,
        message: 'Koneksi terputus',
      );

      await expectLater(
        repository.getPlants(),
        throwsA(
          predicate(
            (e) => e is Exception && e.toString().contains('Koneksi terputus'),
          ),
        ),
      );
    });
  });

  group('getPopularPlants', () {
    test('mengirim limit dan memparsing scan_count', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [herbJson(id: 'jahe', scanCount: 42)],
      });

      final items = await repository.getPopularPlants(limit: 5);

      expect(adapter.lastRequest.path, '/api/plants/popular');
      expect(adapter.lastRequest.queryParameters, {'limit': 5});
      expect(items.single.scanCount, 42);
    });

    test('menyaring tanaman bukan herbal', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [
          herbJson(id: 'jahe'),
          herbJson(id: 'bukan_herbal', kategoriId: 'bukan_herbal'),
        ],
      });

      final items = await repository.getPopularPlants();

      expect(items.map((e) => e.id), ['jahe']);
    });

    test('meneruskan pesan detail saat gagal', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Gagal populer'}, statusCode: 500);

      await expectLater(
        repository.getPopularPlants(),
        throwsA(
          predicate(
            (e) => e is Exception && e.toString().contains('Gagal populer'),
          ),
        ),
      );
    });
  });

  group('getPlantDetail', () {
    test('memparsing detail tanaman', () async {
      adapter.handler = (options, body) =>
          jsonResponse(herbJson(id: 'jahe', name: 'Jahe'));

      final item = await repository.getPlantDetail('jahe');

      expect(adapter.lastRequest.path, '/api/plants/jahe');
      expect(item?.name, 'Jahe');
    });

    test('mengembalikan null bila body bukan objek', () async {
      adapter.handler = (options, body) => jsonResponse(<dynamic>[]);

      final item = await repository.getPlantDetail('jahe');

      expect(item, isNull);
    });

    test('meneruskan pesan detail saat detail gagal dimuat', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Tanaman tidak ditemukan'}, statusCode: 404);

      await expectLater(
        repository.getPlantDetail('tidak-ada'),
        throwsA(
          predicate(
            (e) =>
                e is Exception &&
                e.toString().contains('Tanaman tidak ditemukan'),
          ),
        ),
      );
    });
  });
}

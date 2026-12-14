import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/core/constants/app_env.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUpAll(initTestEnv);

  group('AppEnv.baseUrl & endpoint', () {
    test('membaca BASE_URL dari environment', () {
      expect(AppEnv.baseUrl, testBaseUrl);
    });

    test('menyusun endpoint API', () {
      expect(AppEnv.plants, '$testBaseUrl/api/plants');
      expect(AppEnv.plantDetail('jahe'), '$testBaseUrl/api/plants/jahe');
      expect(
        AppEnv.popularPlants(5),
        '$testBaseUrl/api/plants/popular?limit=5',
      );
      expect(AppEnv.classify, '$testBaseUrl/api/classify');
    });
  });

  group('AppEnv.plantImageUrl', () {
    test('URL absolut dikembalikan apa adanya', () {
      expect(
        AppEnv.plantImageUrl('https://cdn.test/jahe.jpg'),
        'https://cdn.test/jahe.jpg',
      );
      expect(
        AppEnv.plantImageUrl('http://cdn.test/jahe.jpg'),
        'http://cdn.test/jahe.jpg',
      );
    });

    test('path static/plants tidak diduplikasi', () {
      expect(
        AppEnv.plantImageUrl('static/plants/jahe.jpg'),
        '$testBaseUrl/static/plants/jahe.jpg',
      );
      expect(
        AppEnv.plantImageUrl('/static/plants/jahe.jpg'),
        '$testBaseUrl/static/plants/jahe.jpg',
      );
    });

    test('nama file saja dipetakan ke folder static/plants', () {
      expect(
        AppEnv.plantImageUrl('jahe.jpg'),
        '$testBaseUrl/static/plants/jahe.jpg',
      );
    });

    test('path dengan folder hanya memakai nama filenya', () {
      expect(
        AppEnv.plantImageUrl('/var/data/plants/jahe.jpg'),
        '$testBaseUrl/static/plants/jahe.jpg',
      );
      expect(
        AppEnv.plantImageUrl(r'C:\plants\jahe.jpg'),
        '$testBaseUrl/static/plants/jahe.jpg',
      );
    });
  });

  group('AppEnv.uploadUrl', () {
    test('URL absolut dikembalikan apa adanya', () {
      expect(
        AppEnv.uploadUrl('https://cdn.test/uploads/jahe.jpg'),
        'https://cdn.test/uploads/jahe.jpg',
      );
    });

    test('menambahkan prefix uploads bila belum ada', () {
      expect(AppEnv.uploadUrl('jahe.jpg'), '$testBaseUrl/uploads/jahe.jpg');
      expect(
        AppEnv.uploadUrl('/uploads/jahe.jpg'),
        '$testBaseUrl/uploads/jahe.jpg',
      );
      expect(
        AppEnv.uploadUrl('uploads/jahe.jpg'),
        '$testBaseUrl/uploads/jahe.jpg',
      );
    });
  });
}

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/core/constants/app_env.dart';

/// Test ini sengaja TIDAK memanggil `dotenv.testLoad` agar meniru kondisi
/// `.env` gagal dimuat. Sebelumnya kondisi ini membuat `AppEnv.baseUrl`
/// melempar `NotInitializedError`, sehingga `dioProvider` masuk error state
/// permanen dan memunculkan `ProviderException` di log.
void main() {
  test('dotenv memang belum diinisialisasi pada test ini', () {
    expect(dotenv.isInitialized, isFalse);
  });

  test('memakai BASE_URL default saat .env belum dimuat', () {
    expect(AppEnv.baseUrl, 'http://127.0.0.1:8000');
    expect(AppEnv.plants, 'http://127.0.0.1:8000/api/plants');
    expect(
      AppEnv.plantImageUrl('jahe.jpg'),
      'http://127.0.0.1:8000/static/plants/jahe.jpg',
    );
  });

  test('tidak melempar error saat menyusun URL', () {
    expect(() => AppEnv.baseUrl, returnsNormally);
    expect(() => AppEnv.classify, returnsNormally);
    expect(() => AppEnv.popularPlants(10), returnsNormally);
  });
}

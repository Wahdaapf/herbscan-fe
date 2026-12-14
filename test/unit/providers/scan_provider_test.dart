import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:herbscan/features/scan/data/scan_repository.dart';
import 'package:herbscan/features/scan/providers/scan_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

class _FakeScanRepository extends ScanRepository {
  _FakeScanRepository({this.result, this.error}) : super(Dio());

  final ScanClassificationResult? result;
  final Object? error;

  int calls = 0;
  String? lastDeviceId;
  String? lastFileName;
  bool? lastHadBytes;

  @override
  Future<ScanClassificationResult> classifyLeaf({
    String? filePath,
    Uint8List? imageBytes,
    String? fileName,
    String? deviceId,
  }) async {
    calls++;
    lastDeviceId = deviceId;
    lastFileName = fileName;
    lastHadBytes = imageBytes != null;
    if (error != null) throw error!;
    return result!;
  }
}

ScanClassificationResult buildResult() {
  final herb = HerbItem(
    id: 'jahe',
    name: 'Jahe',
    latinName: 'Zingiber officinale',
    image: 'jahe.jpg',
    imageUrl: '$testBaseUrl/static/plants/jahe.jpeg',
  );
  return ScanClassificationResult(
    classId: herb.id,
    plantName: herb.name,
    latinName: herb.latinName,
    confidence: 0.9,
    confidencePercent: 90,
    confidenceLevel: 'high',
    isHerbal: true,
    herbItem: herb,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(initTestEnv);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ProviderContainer makeContainer(ScanRepository repo) {
    final container = ProviderContainer(
      overrides: [scanRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('ScanNotifier.classifyImage', () {
    test('menyimpan hasil dan mengembalikannya saat sukses', () async {
      final expected = buildResult();
      final repo = _FakeScanRepository(result: expected);
      final container = makeContainer(repo);

      final result = await container
          .read(scanProvider.notifier)
          .classifyImage(
            imageBytes: Uint8List.fromList([1, 2]),
            fileName: 'daun.jpg',
            deviceId: 'dev_test',
          );

      expect(result, same(expected));
      expect(repo.calls, 1);
      expect(repo.lastDeviceId, 'dev_test');
      expect(repo.lastFileName, 'daun.jpg');
      expect(repo.lastHadBytes, isTrue);

      final state = container.read(scanProvider);
      expect(state.isScanning, isFalse);
      expect(state.scanResult.hasValue, isTrue);
      expect(state.scanResult.requireValue, same(expected));
    });

    test('membuat device id otomatis bila tidak diberikan', () async {
      final repo = _FakeScanRepository(result: buildResult());
      final container = makeContainer(repo);

      await container
          .read(scanProvider.notifier)
          .classifyImage(imageBytes: Uint8List.fromList([1]));

      expect(repo.lastDeviceId, isNotNull);
      expect(repo.lastDeviceId, startsWith('dev_'));
    });

    test('menyimpan error ke state lalu melempar ulang', () async {
      final repo = _FakeScanRepository(
        error: const ScanException('Server bermasalah'),
      );
      final container = makeContainer(repo);

      await expectLater(
        container
            .read(scanProvider.notifier)
            .classifyImage(imageBytes: Uint8List.fromList([1])),
        throwsA(isA<ScanException>()),
      );

      final state = container.read(scanProvider);
      expect(state.isScanning, isFalse);
      expect(state.scanResult.hasError, isTrue);
      expect(state.scanResult.error.toString(), contains('Server bermasalah'));
    });

    test('reset mengembalikan state ke awal', () async {
      final repo = _FakeScanRepository(result: buildResult());
      final container = makeContainer(repo);
      final notifier = container.read(scanProvider.notifier);

      await notifier.classifyImage(
        imageBytes: Uint8List.fromList([1]),
        filePath: '/tmp/daun.jpg',
      );
      expect(
        container.read(scanProvider).lastScannedImagePath,
        '/tmp/daun.jpg',
      );

      notifier.reset();

      final state = container.read(scanProvider);
      expect(state.isScanning, isFalse);
      expect(state.scanResult.hasValue, isTrue);
      expect(state.scanResult.requireValue, isNull);
      expect(state.lastScannedImagePath, isNull);
    });
  });
}

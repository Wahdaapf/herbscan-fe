import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/detail_tanaman/providers/detail_tanaman_provider.dart';
import 'package:herbscan/features/katalog/data/katalog_repository.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';

import '../helpers/test_helpers.dart';

class _FakeKatalogRepository extends KatalogRepository {
  _FakeKatalogRepository({this.plant, this.error}) : super(Dio());

  final HerbItem? plant;
  final Object? error;

  int detailCalls = 0;
  String? lastClassId;

  @override
  Future<HerbItem?> getPlantDetail(String classId) async {
    detailCalls++;
    lastClassId = classId;
    if (error != null) throw error!;
    return plant;
  }
}

void main() {
  late HerbItem jahe;

  setUpAll(() {
    initTestEnv();
    jahe = HerbItem.fromJson(herbJson(id: 'jahe', name: 'Jahe'));
  });

  ProviderContainer makeContainer(KatalogRepository repo) {
    final container = ProviderContainer(
      overrides: [katalogRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('DetailTanamanNotifier.loadDetail', () {
    test('memuat detail dari repository', () async {
      final repo = _FakeKatalogRepository(plant: jahe);
      final container = makeContainer(repo);

      await container.read(detailTanamanProvider.notifier).loadDetail('jahe');

      final state = container.read(detailTanamanProvider);
      expect(repo.detailCalls, 1);
      expect(repo.lastClassId, 'jahe');
      expect(state.plant.requireValue?.id, 'jahe');
      expect(state.isBookmarked, isFalse);
    });

    test('memakai initialData tanpa memanggil repository', () async {
      final repo = _FakeKatalogRepository(plant: jahe);
      final container = makeContainer(repo);
      final initial = jahe.copyWith(isBookmarked: true);

      await container
          .read(detailTanamanProvider.notifier)
          .loadDetail('jahe', initialData: initial);

      final state = container.read(detailTanamanProvider);
      expect(repo.detailCalls, 0);
      expect(state.plant.requireValue, same(initial));
      expect(state.isBookmarked, isTrue);
    });

    test('menyimpan error ke state saat gagal memuat', () async {
      final repo = _FakeKatalogRepository(error: Exception('Server mati'));
      final container = makeContainer(repo);

      await container.read(detailTanamanProvider.notifier).loadDetail('jahe');

      final state = container.read(detailTanamanProvider);
      expect(state.plant.hasError, isTrue);
      expect(state.plant.error.toString(), contains('Server mati'));
    });

    test('hasil null tetap menjadi state data kosong', () async {
      final repo = _FakeKatalogRepository();
      final container = makeContainer(repo);

      await container.read(detailTanamanProvider.notifier).loadDetail('hilang');

      final state = container.read(detailTanamanProvider);
      expect(state.plant.hasValue, isTrue);
      expect(state.plant.requireValue, isNull);
      expect(state.isBookmarked, isFalse);
    });
  });

  group('DetailTanamanNotifier.toggleBookmark', () {
    test('membalik status bookmark', () async {
      final repo = _FakeKatalogRepository(plant: jahe);
      final container = makeContainer(repo);
      final notifier = container.read(detailTanamanProvider.notifier);

      await notifier.loadDetail('jahe');
      notifier.toggleBookmark();
      expect(container.read(detailTanamanProvider).isBookmarked, isTrue);

      notifier.toggleBookmark();
      expect(container.read(detailTanamanProvider).isBookmarked, isFalse);
    });
  });
}

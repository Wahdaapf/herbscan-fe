import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/katalog/data/katalog_repository.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:herbscan/features/katalog/providers/katalog_provider.dart';

import '../helpers/test_helpers.dart';

HerbItem plant({
  required String id,
  required String name,
  String latinName = '',
  List<String> tags = const [],
  String? description,
  List<HerbBenefitItem> benefits = const [],
  List<String> categories = const ['Semua'],
  bool isBookmarked = false,
}) {
  return HerbItem(
    id: id,
    name: name,
    latinName: latinName,
    tags: tags,
    description: description,
    benefits: benefits,
    categories: categories,
    image: '$id.jpg',
    imageUrl: '$testBaseUrl/static/plants/$id.jpeg',
    isBookmarked: isBookmarked,
  );
}

class _FakeKatalogRepository extends KatalogRepository {
  _FakeKatalogRepository({
    this.plants = const [],
    this.popular = const [],
    this.popularError,
    this.error,
  }) : super(Dio());

  final List<HerbItem> plants;
  final List<HerbItem> popular;
  final Object? popularError;
  final Object? error;

  int getPlantsCalls = 0;

  @override
  Future<List<HerbItem>> getPlants({String? search}) async {
    getPlantsCalls++;
    if (error != null) throw error!;
    if (search == null || search.trim().isEmpty) return plants;
    final q = search.toLowerCase().trim();
    return plants.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  @override
  Future<List<HerbItem>> getPopularPlants({int limit = 10}) async {
    if (popularError != null) throw popularError!;
    return popular;
  }

  @override
  Future<HerbItem?> getPlantDetail(String classId) async {
    for (final p in plants) {
      if (p.id == classId) return p;
    }
    return null;
  }
}

void main() {
  setUpAll(initTestEnv);

  // Bungkam log debugPrint yang memang sengaja dipicu oleh skenario error.
  final originalDebugPrint = debugPrint;
  setUp(() => debugPrint = (String? message, {int? wrapWidth}) {});
  tearDown(() => debugPrint = originalDebugPrint);

  final jahe = plant(
    id: 'jahe',
    name: 'Jahe',
    latinName: 'Zingiber officinale',
    tags: const ['hangat'],
    description: 'Meredakan masuk angin',
    benefits: const [
      HerbBenefitItem(
        icon: 'fire',
        name: 'Menghangatkan',
        description: 'Badan terasa hangat',
      ),
    ],
    categories: const ['Semua', 'Imunitas'],
  );
  final kunyit = plant(
    id: 'kunyit',
    name: 'Kunyit',
    latinName: 'Curcuma longa',
    categories: const ['Semua', 'Pencernaan'],
  );
  final tempuyung = plant(
    id: 'tempuyung',
    name: 'Tempuyung',
    latinName: 'Sonchus arvensis',
    categories: const ['Semua', 'Darah Tinggi'],
    isBookmarked: true,
  );

  group('KatalogState.filteredHerbs', () {
    KatalogState state({
      List<HerbItem>? items,
      String search = '',
      String category = 'Semua',
      String sort = 'Popular',
      Set<String> bookmarks = const {},
      AsyncValue<List<HerbItem>>? plants,
    }) {
      return KatalogState(
        plants: plants ?? AsyncValue.data(items ?? [jahe, kunyit, tempuyung]),
        searchQuery: search,
        selectedCategory: category,
        selectedSort: sort,
        bookmarkedIds: bookmarks,
      );
    }

    test('mengembalikan semua item pada filter default', () {
      expect(state().filteredHerbs.map((e) => e.id), [
        'jahe',
        'kunyit',
        'tempuyung',
      ]);
    });

    test('mencari berdasarkan nama, latin, tag, deskripsi, dan manfaat', () {
      expect(state(search: 'jahe').filteredHerbs.map((e) => e.id), ['jahe']);
      expect(state(search: 'CURCUMA').filteredHerbs.map((e) => e.id), [
        'kunyit',
      ]);
      expect(state(search: 'hangat').filteredHerbs.map((e) => e.id), ['jahe']);
      expect(state(search: 'masuk angin').filteredHerbs.map((e) => e.id), [
        'jahe',
      ]);
      expect(state(search: 'badan terasa').filteredHerbs.map((e) => e.id), [
        'jahe',
      ]);
    });

    test('menyaring berdasarkan kategori', () {
      expect(state(category: 'Darah Tinggi').filteredHerbs.map((e) => e.id), [
        'tempuyung',
      ]);
      expect(state(category: 'Tidak Ada').filteredHerbs, isEmpty);
    });

    test('menggabungkan filter kategori dan pencarian', () {
      expect(
        state(category: 'Imunitas', search: 'kunyit').filteredHerbs,
        isEmpty,
      );
    });

    test('mengurutkan A-Z dan Z-A', () {
      expect(state(sort: 'A-Z').filteredHerbs.map((e) => e.name), [
        'Jahe',
        'Kunyit',
        'Tempuyung',
      ]);
      expect(state(sort: 'Z-A').filteredHerbs.map((e) => e.name), [
        'Tempuyung',
        'Kunyit',
        'Jahe',
      ]);
    });

    test('menerapkan status bookmark dari state dan model', () {
      final hasil = state(bookmarks: {'jahe'}).filteredHerbs;

      expect(hasil.firstWhere((e) => e.id == 'jahe').isBookmarked, isTrue);
      expect(hasil.firstWhere((e) => e.id == 'tempuyung').isBookmarked, isTrue);
      expect(hasil.firstWhere((e) => e.id == 'kunyit').isBookmarked, isFalse);
    });

    test('mengembalikan list kosong saat data masih loading / error', () {
      expect(state(plants: const AsyncValue.loading()).filteredHerbs, isEmpty);
      expect(
        state(
          plants: AsyncValue.error(Exception('x'), StackTrace.empty),
        ).filteredHerbs,
        isEmpty,
      );
    });
  });

  group('KatalogNotifier', () {
    test('memuat data dari repository', () async {
      final repo = _FakeKatalogRepository(plants: [jahe, kunyit]);
      final container = ProviderContainer(
        overrides: [katalogRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container.read(katalogProvider.notifier).loadPlants();

      final state = container.read(katalogProvider);
      expect(state.plants.hasValue, isTrue);
      expect(state.plants.requireValue.map((e) => e.id), ['jahe', 'kunyit']);
    });

    test('menyimpan error ke state saat gagal memuat', () async {
      final repo = _FakeKatalogRepository(error: Exception('Server mati'));
      final container = ProviderContainer(
        overrides: [katalogRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container.read(katalogProvider.notifier).loadPlants();

      final state = container.read(katalogProvider);
      expect(state.plants.hasError, isTrue);
      expect(state.plants.error.toString(), contains('Server mati'));
    });

    test('setter filter dan toggle bookmark memperbarui state', () async {
      final repo = _FakeKatalogRepository(plants: [jahe]);
      final container = ProviderContainer(
        overrides: [katalogRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(katalogProvider.notifier);
      await notifier.loadPlants();

      notifier.setSearchQuery('ja');
      notifier.setSelectedCategory('Imunitas');
      notifier.setSelectedSort('A-Z');
      notifier.toggleBookmark('jahe');

      var state = container.read(katalogProvider);
      expect(state.searchQuery, 'ja');
      expect(state.selectedCategory, 'Imunitas');
      expect(state.selectedSort, 'A-Z');
      expect(state.bookmarkedIds, {'jahe'});

      notifier.toggleBookmark('jahe');
      state = container.read(katalogProvider);
      expect(state.bookmarkedIds, isEmpty);
    });
  });

  group('popularPlantsProvider', () {
    test('memakai data populer bila tersedia', () async {
      final repo = _FakeKatalogRepository(
        popular: [jahe.copyWith(scanCount: 30)],
        plants: [kunyitFallback()],
      );
      final container = ProviderContainer(
        overrides: [katalogRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final items = await container.read(popularPlantsProvider.future);

      expect(items.single.id, 'jahe');
      expect(items.single.scanCount, 30);
      expect(repo.getPlantsCalls, 0);
    });

    test('fallback ke katalog bila endpoint populer gagal', () async {
      final repo = _FakeKatalogRepository(
        popularError: Exception('gagal'),
        plants: [kunyit],
      );
      final container = ProviderContainer(
        overrides: [katalogRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final items = await container.read(popularPlantsProvider.future);

      expect(items.map((e) => e.id), ['kunyit']);
      expect(repo.getPlantsCalls, 1);
    });

    test('fallback ke katalog bila data populer kosong', () async {
      final repo = _FakeKatalogRepository(popular: const [], plants: [jahe]);
      final container = ProviderContainer(
        overrides: [katalogRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final items = await container.read(popularPlantsProvider.future);

      expect(items.map((e) => e.id), ['jahe']);
    });
  });
}

HerbItem kunyitFallback() {
  return plant(id: 'kunyit', name: 'Kunyit');
}

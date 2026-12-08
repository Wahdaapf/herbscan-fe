import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/katalog_repository.dart';
import '../models/herb_item.dart';

class KatalogState {
  final AsyncValue<List<HerbItem>> plants;
  final String searchQuery;
  final String selectedCategory;
  final String selectedSort;
  final Set<String> bookmarkedIds;

  const KatalogState({
    required this.plants,
    this.searchQuery = '',
    this.selectedCategory = 'Semua',
    this.selectedSort = 'Popular',
    this.bookmarkedIds = const {},
  });

  /// Daftar tanaman yang sudah difilter berdasarkan pencarian, kategori, dan disortir
  List<HerbItem> get filteredHerbs {
    return plants.maybeWhen(
      data: (items) {
        var list = items.map((item) {
          final isBookmarked = bookmarkedIds.contains(item.id) || item.isBookmarked;
          return item.copyWith(isBookmarked: isBookmarked);
        }).where((item) {
          final matchesCategory = selectedCategory == 'Semua' ||
              item.categories.contains(selectedCategory);
          final q = searchQuery.toLowerCase().trim();
          final matchesSearch = q.isEmpty ||
              item.name.toLowerCase().contains(q) ||
              item.latinName.toLowerCase().contains(q) ||
              item.tags.any((tag) => tag.toLowerCase().contains(q)) ||
              (item.description != null &&
                  item.description!.toLowerCase().contains(q)) ||
              item.benefits.any((b) =>
                  b.name.toLowerCase().contains(q) ||
                  b.description.toLowerCase().contains(q));
          return matchesCategory && matchesSearch;
        }).toList();

        if (selectedSort == 'A-Z') {
          list.sort((a, b) => a.name.compareTo(b.name));
        } else if (selectedSort == 'Z-A') {
          list.sort((a, b) => b.name.compareTo(a.name));
        }
        return list;
      },
      orElse: () => [],
    );
  }

  KatalogState copyWith({
    AsyncValue<List<HerbItem>>? plants,
    String? searchQuery,
    String? selectedCategory,
    String? selectedSort,
    Set<String>? bookmarkedIds,
  }) {
    return KatalogState(
      plants: plants ?? this.plants,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSort: selectedSort ?? this.selectedSort,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
    );
  }
}

class KatalogNotifier extends Notifier<KatalogState> {
  @override
  KatalogState build() {
    // Memuat data pertama kali secara otomatis
    Future.microtask(() => loadPlants());
    return const KatalogState(plants: AsyncValue.loading());
  }

  /// Memuat data dari API GET /api/plants
  Future<void> loadPlants({String? search}) async {
    state = state.copyWith(plants: const AsyncValue.loading());
    try {
      final repo = ref.read(katalogRepositoryProvider);
      final items = await repo.getPlants(search: search);
      state = state.copyWith(plants: AsyncValue.data(items));
    } catch (e, st) {
      state = state.copyWith(plants: AsyncValue.error(e, st));
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSelectedCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSelectedSort(String sort) {
    state = state.copyWith(selectedSort: sort);
  }

  void toggleBookmark(String id) {
    final updated = Set<String>.from(state.bookmarkedIds);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    state = state.copyWith(bookmarkedIds: updated);
  }

  /// Pull-to-refresh
  Future<void> refresh() async {
    await loadPlants(
      search: state.searchQuery.trim().isNotEmpty ? state.searchQuery : null,
    );
  }
}

/// Provider utama untuk halaman katalog
final katalogProvider =
    NotifierProvider<KatalogNotifier, KatalogState>(KatalogNotifier.new);

/// Provider tanaman populer untuk beranda.
///
/// Mengambil data dari `GET /api/plants/popular` (sudah diurutkan berdasarkan
/// jumlah scan). Bila endpoint gagal atau belum berisi data, otomatis jatuh
/// kembali ke katalog biasa supaya beranda tetap tampil.
final popularPlantsProvider = FutureProvider<List<HerbItem>>((ref) async {
  final repo = ref.watch(katalogRepositoryProvider);
  try {
    final items = await repo.getPopularPlants(limit: 10);
    if (items.isNotEmpty) return items;
  } catch (e) {
    debugPrint('Gagal memuat tanaman populer, memakai katalog: $e');
  }
  return repo.getPlants();
});

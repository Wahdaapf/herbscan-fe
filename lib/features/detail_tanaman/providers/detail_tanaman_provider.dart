import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../katalog/data/katalog_repository.dart';
import '../../katalog/models/herb_item.dart';

class DetailTanamanState {
  final AsyncValue<HerbItem?> plant;
  final bool isBookmarked;

  const DetailTanamanState({
    required this.plant,
    this.isBookmarked = false,
  });

  DetailTanamanState copyWith({
    AsyncValue<HerbItem?>? plant,
    bool? isBookmarked,
  }) {
    return DetailTanamanState(
      plant: plant ?? this.plant,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

class DetailTanamanNotifier extends Notifier<DetailTanamanState> {
  @override
  DetailTanamanState build() {
    return const DetailTanamanState(plant: AsyncValue.loading());
  }

  /// Memuat data detail tanaman berdasarkan [classId] dari API
  Future<void> loadDetail(String classId, {HerbItem? initialData}) async {
    if (initialData != null) {
      state = state.copyWith(
        plant: AsyncValue.data(initialData),
        isBookmarked: initialData.isBookmarked,
      );
      return;
    }

    state = state.copyWith(plant: const AsyncValue.loading());
    try {
      final repo = ref.read(katalogRepositoryProvider);
      final plant = await repo.getPlantDetail(classId);
      state = state.copyWith(
        plant: AsyncValue.data(plant),
        isBookmarked: plant?.isBookmarked ?? false,
      );
    } catch (e, st) {
      state = state.copyWith(plant: AsyncValue.error(e, st));
    }
  }

  void toggleBookmark() {
    state = state.copyWith(isBookmarked: !state.isBookmarked);
  }
}

/// Provider utama untuk halaman detail tanaman (sama persis polanya dengan katalogProvider)
final detailTanamanProvider =
    NotifierProvider<DetailTanamanNotifier, DetailTanamanState>(
  DetailTanamanNotifier.new,
);

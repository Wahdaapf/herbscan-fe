import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:herbscan/features/katalog/providers/katalog_provider.dart';
import 'package:herbscan/features/bookmark/providers/bookmark_provider.dart';
import 'package:herbscan/shared/components/cards/app_cards.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/inputs/app_search_bar.dart';
import 'package:herbscan/shared/components/navigation/app_bottom_bar.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';
import 'widgets/katalog_category_pills.dart';
import 'widgets/katalog_empty_widget.dart';
import 'widgets/katalog_error_widget.dart';
import 'widgets/katalog_skeleton_card.dart';
import 'widgets/katalog_status_bar.dart';
import 'widgets/katalog_verified_banner.dart';

class KatalogPage extends ConsumerStatefulWidget {
  final bool showBottomBar;

  const KatalogPage({super.key, this.showBottomBar = true});

  @override
  ConsumerState<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends ConsumerState<KatalogPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = const [
    'Semua',
    'Imunitas',
    'Diabetes',
    'Kolesterol',
    'Darah Tinggi',
    'Pencernaan',
    'Batuk & Flu',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      ref.read(katalogProvider.notifier).setSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final katalogState = ref.watch(katalogProvider);
    final filteredList = katalogState.filteredHerbs;
    final plantsAsync = katalogState.plants;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          // Wrapper 90% lebar layar
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.90,
            child: RefreshIndicator(
              color: AppColors.mainGreen,
              onRefresh: () => ref.read(katalogProvider.notifier).refresh(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // Header Judul: "Katalog Daun Herbal"
                  SliverToBoxAdapter(
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        'Katalog Daun Herbal',
                        textAlign: TextAlign.center,
                        style: AppTypography.h2.copyWith(
                          color: AppColors.black,
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 18)),

                  // Input Pencarian
                  SliverToBoxAdapter(
                    child: AppSearchBar(
                      controller: _searchController,
                      hintText: 'Cari nama tanaman, khasiat, atau penyakit...',
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 14)),

                  // Kategori Filter (Pills Horizontal)
                  SliverToBoxAdapter(
                    child: KatalogCategoryPills(
                      categories: _categories,
                      selectedCategory: katalogState.selectedCategory,
                      onSelectCategory: (category) {
                        ref
                            .read(katalogProvider.notifier)
                            .setSelectedCategory(category);
                      },
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // Banner Verifikasi Farmakope
                  const SliverToBoxAdapter(child: KatalogVerifiedBanner()),

                  const SliverToBoxAdapter(child: SizedBox(height: 18)),

                  // Baris Status: Jumlah Tanaman & Dropdown Sort
                  SliverToBoxAdapter(
                    child: KatalogStatusBar(
                      count: filteredList.length,
                      selectedSort: katalogState.selectedSort,
                      onSortChanged: (sort) {
                        ref
                            .read(katalogProvider.notifier)
                            .setSelectedSort(sort);
                      },
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 14)),

                  // Konten Tanaman (Loading / Error / Empty / Grid Data dengan Tinggi Fleksibel)
                  ..._buildPlantSlivers(plantsAsync, filteredList),

                  // Jarak bawah agar tidak tertutup floating bottom bar
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomBar
          ? Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFFBFBFB).withValues(alpha: 0.0),
                            const Color(0xFFFBFBFB).withValues(alpha: 0.6),
                            const Color(0xFFFBFBFB).withValues(alpha: 0.9),
                            const Color(0xFFFBFBFB),
                          ],
                          stops: const [0.0, 0.3, 0.65, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 30, bottom: 16),
                  child: AppBottomBar(
                    currentIndex: 1,
                    onTap: (index) {
                      if (index == 0) {
                        context.go('/dashboard');
                      } else if (index == 2) {
                        context.go('/artikel');
                      } else if (index == 3) {
                        context.go('/bookmark');
                      }
                    },
                    onScanTap: () {
                      context.push('/scan');
                    },
                  ),
                ),
              ],
            )
          : null,
    );
  }

  // --- Sliver Builder untuk Konten Tanaman -----------------------------------

  List<Widget> _buildPlantSlivers(
    AsyncValue<List<HerbItem>> plantsAsync,
    List<HerbItem> filteredList,
  ) {
    // 1. Kondisi Loading Pertama Kali (belum ada data)
    if (plantsAsync.isLoading && filteredList.isEmpty) {
      return [
        SliverMasonryGrid.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
          itemBuilder: (context, index) => const KatalogSkeletonCard(),
          childCount: 4,
        ),
      ];
    }

    // 2. Kondisi Error API
    if (plantsAsync.hasError && filteredList.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: KatalogErrorWidget(
            errorMessage: plantsAsync.error.toString(),
            onRetry: () {
              ref.read(katalogProvider.notifier).loadPlants();
            },
          ),
        ),
      ];
    }

    // 3. Kondisi Data Kosong
    if (filteredList.isEmpty) {
      return const [SliverToBoxAdapter(child: KatalogEmptyWidget())];
    }

    // 4. Kondisi Sukses Menampilkan Data (Tinggi Fleksibel & Dinamis)
    return [
      SliverMasonryGrid.count(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 14,
        itemBuilder: (context, index) {
          final plant = filteredList[index];
          final isBookmarked =
              ref.watch(bookmarkProvider).isHerbBookmarked(plant.id);
          return AppCard.type1(
            title: plant.name,
            subtitle: plant.latinName,
            imageUrl: plant.imageUrl,
            tags: plant.tags,
            isBookmarked: isBookmarked,
            onBookmarkTap: () {
              ref.read(bookmarkProvider.notifier).toggleHerbBookmark(plant);
              ref.read(katalogProvider.notifier).toggleBookmark(plant.id);
            },
            onTap: () {
              context.push(
                '/katalog/detail/${plant.classId}',
                extra: plant,
              );
            },
          );
        },
        childCount: filteredList.length,
      ),
    ];
  }
}

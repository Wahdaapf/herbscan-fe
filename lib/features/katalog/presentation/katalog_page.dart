import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:herbscan/shared/components/cards/app_cards.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/inputs/app_search_bar.dart';
import 'package:herbscan/shared/components/navigation/app_bottom_bar.dart';

class KatalogPage extends StatefulWidget {
  final bool showBottomBar;

  const KatalogPage({super.key, this.showBottomBar = true});

  @override
  State<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends State<KatalogPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'Semua',
    'Imunitas',
    'Diabetes',
    'Kolesterol',
    'Darah Tinggi',
    'Pencernaan',
    'Batuk & Flu',
  ];

  String _selectedCategory = 'Semua';
  String _selectedSort = 'Popular';
  String _searchQuery = '';

  late List<HerbItem> _herbs;

  @override
  void initState() {
    super.initState();
    _herbs = _initialHerbData;
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleBookmark(String id) {
    setState(() {
      _herbs = _herbs.map((item) {
        if (item.id == id) {
          return item.copyWith(isBookmarked: !item.isBookmarked);
        }
        return item;
      }).toList();
    });
  }

  List<HerbItem> get _filteredHerbs {
    var list = _herbs.where((item) {
      final matchesCategory =
          _selectedCategory == 'Semua' ||
          item.categories.contains(_selectedCategory);
      final matchesSearch =
          _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery) ||
          item.latinName.toLowerCase().contains(_searchQuery) ||
          item.tags.any((tag) => tag.toLowerCase().contains(_searchQuery));
      return matchesCategory && matchesSearch;
    }).toList();

    if (_selectedSort == 'A-Z') {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else if (_selectedSort == 'Z-A') {
      list.sort((a, b) => b.name.compareTo(a.name));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredHerbs;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          // ===================================================================
          // WRAPPER 90% WIDTH:
          // Membatasi lebar seluruh elemen halaman katalog menjadi 90% layar,
          // sedangkan semua komponen di dalamnya tetap mengisi width 100% wrapper.
          // ===================================================================
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.90,
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Header Judul: "Katalog Daun Herbal"
                SliverToBoxAdapter(
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      'Katalog Daun Herbal',
                      textAlign: TextAlign.center,
                      style: AppTypography.h2.copyWith(color: AppColors.black),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 18)),

                // Input Pencarian
                SliverToBoxAdapter(
                  child: AppSearchBar(controller: _searchController),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // Kategori Filter (Pills Horizontal)
                SliverToBoxAdapter(child: _buildCategoryPills()),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Banner Verifikasi Farmakope
                SliverToBoxAdapter(child: _buildVerifiedBanner()),

                const SliverToBoxAdapter(child: SizedBox(height: 18)),

                // Baris Status: Jumlah Tanaman & Dropdown Sort
                SliverToBoxAdapter(child: _buildStatusBar(filteredList.length)),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // Grid Kartu Tanaman Herbal (2 Kolom)
                if (filteredList.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'Tidak ada tanaman herbal ditemukan.',
                          style: AppTypography.bodyLarge,
                        ),
                      ),
                    ),
                  )
                else
                  SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.73,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final plant = filteredList[index];
                      return AppCard.type1(
                        title: plant.name,
                        subtitle: plant.latinName,
                        imageUrl: plant.imageUrl,
                        tags: plant.tags,
                        isBookmarked: plant.isBookmarked,
                        onBookmarkTap: () => _toggleBookmark(plant.id),
                      );
                    }, childCount: filteredList.length),
                  ),

                // Jarak bawah agar kartu terakhir saat di-scroll mentok tidak tertutup floating bottom bar
                const SliverToBoxAdapter(child: SizedBox(height: 90)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomBar
          ? Padding(
              padding: const EdgeInsets.only(bottom: 16),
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
            )
          : null,
    );
  }

  // --- Subcomponents ---------------------------------------------------------

  Widget _buildCategoryPills() {
    return SizedBox(
      width: double.infinity,
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.mainGreen
                    : const Color(0xFFEEF2F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  category,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.white
                        : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVerifiedBanner() {
    return SizedBox(
      width: double.infinity,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.accentGreen,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFD9F4A4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.mainGreen.withValues(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.verified_outlined,
                  color: AppColors.mainGreen,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Telah Terverifikasi Farmakope',
                    style: AppTypography.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mainGreenHover,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Rujukan standar herbal resmi BPOM & WHO',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF2C5628),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(int count) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.black,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                '679 Tanaman Tersedia',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            initialValue: _selectedSort,
            onSelected: (val) {
              setState(() {
                _selectedSort = val;
              });
            },
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'Popular',
                child: Text(
                  'Popular',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.titleText,
                    fontWeight: _selectedSort == 'Popular'
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
              PopupMenuItem(
                value: 'A-Z',
                child: Text(
                  'A-Z',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.titleText,
                    fontWeight: _selectedSort == 'A-Z'
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
              PopupMenuItem(
                value: 'Z-A',
                child: Text(
                  'Z-A',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.titleText,
                    fontWeight: _selectedSort == 'Z-A'
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedSort,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Sample Data Menyesuaikan Gambar -----------------------------------------

final List<HerbItem> _initialHerbData = [
  const HerbItem(
    id: '1',
    name: 'Sambiloto',
    latinName: 'Andrographis paniculata',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Imunitas', 'Diabetes'],
  ),
  const HerbItem(
    id: '2',
    name: 'Daun Kelor',
    latinName: 'Moringa oleifera',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1545241047-6083a3684587?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Imunitas', 'Kolesterol'],
  ),
  const HerbItem(
    id: '3',
    name: 'Daun Ganja',
    latinName: 'Cannabis sativa',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1603909223429-69bb7101f420?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Imunitas'],
  ),
  const HerbItem(
    id: '4',
    name: 'Sambiloto',
    latinName: 'Andrographis paniculata',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Diabetes'],
  ),
  const HerbItem(
    id: '5',
    name: 'Sambiloto',
    latinName: 'Andrographis paniculata',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Imunitas'],
  ),
  const HerbItem(
    id: '6',
    name: 'Daun Kelor',
    latinName: 'Moringa oleifera',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1545241047-6083a3684587?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Kolesterol'],
  ),
  const HerbItem(
    id: '7',
    name: 'Daun Ganja',
    latinName: 'Cannabis sativa',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1603909223429-69bb7101f420?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Diabetes'],
  ),
  const HerbItem(
    id: '8',
    name: 'Sambiloto',
    latinName: 'Andrographis paniculata',
    tags: ['Antioksidan', 'Superfood', 'Antivirus'],
    imageUrl:
        'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80',
    categories: ['Semua', 'Kolesterol'],
  ),
];

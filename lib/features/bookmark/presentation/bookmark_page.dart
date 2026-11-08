import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/features/artikel/models/article_item.dart';
import 'package:herbscan/shared/components/cards/app_cards.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/navigation/app_bottom_bar.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';

class BookmarkPage extends StatefulWidget {
  final bool showBottomBar;

  const BookmarkPage({
    super.key,
    this.showBottomBar = true,
  });

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  // 0: Daun Herbal, 1: Artikel
  int _selectedTabIndex = 0;

  // Data Daun Herbal Tersimpan
  late List<_BookmarkedHerb> _herbBookmarks;

  // Data Artikel Tersimpan
  late List<_BookmarkedArticle> _articleBookmarks;

  @override
  void initState() {
    super.initState();
    _herbBookmarks = List.from(_initialHerbBookmarks);
    _articleBookmarks = List.from(_initialArticleBookmarks);
  }

  void _toggleHerbBookmark(String id) {
    setState(() {
      final index = _herbBookmarks.indexWhere((item) => item.id == id);
      if (index != -1) {
        _herbBookmarks[index] = _herbBookmarks[index].copyWith(
          isBookmarked: !_herbBookmarks[index].isBookmarked,
        );
      }
    });
  }

  void _toggleArticleBookmark(String id) {
    setState(() {
      final index = _articleBookmarks.indexWhere((item) => item.id == id);
      if (index != -1) {
        _articleBookmarks[index] = _articleBookmarks[index].copyWith(
          isBookmarked: !_articleBookmarks[index].isBookmarked,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          // ===================================================================
          // WRAPPER 90% WIDTH:
          // Membatasi lebar seluruh elemen halaman bookmark menjadi 90% layar,
          // sedangkan semua komponen di dalamnya tetap mengisi width 100% wrapper.
          // ===================================================================
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.90,
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Header Judul: "Bookmark"
                SliverToBoxAdapter(
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      'Bookmark',
                      textAlign: TextAlign.center,
                      style: AppTypography.h2.copyWith(
                        color: AppColors.black,
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Tab Bar: "Daun Herbal" & "Artikel"
                SliverToBoxAdapter(
                  child: _buildTabBar(),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Konten List sesuai tab aktif
                if (_selectedTabIndex == 0)
                  _buildHerbBookmarkList()
                else
                  _buildArticleBookmarkList(),

                // Padding bawah agar kartu terakhir tidak tertutup floating bottom bar
                const SliverToBoxAdapter(
                  child: SizedBox(height: 120),
                ),
              ],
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
                    currentIndex: 3, // Tab ke-4: Tersimpan / Bookmark aktif
                    onTap: (index) {
                      if (index == 0) {
                        context.go('/dashboard');
                      } else if (index == 1) {
                        context.go('/katalog');
                      } else if (index == 2) {
                        context.go('/artikel');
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

  // --- Tab Bar Component -----------------------------------------------------

  Widget _buildTabBar() {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Row(
            children: [
              // Tab 1: Daun Herbal
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() => _selectedTabIndex = 0);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Daun Herbal',
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 14.5,
                          fontWeight: _selectedTabIndex == 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedTabIndex == 0
                              ? AppColors.mainGreen
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Tab 2: Artikel
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() => _selectedTabIndex = 1);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Artikel',
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 14.5,
                          fontWeight: _selectedTabIndex == 1
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedTabIndex == 1
                              ? AppColors.mainGreen
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Garis Indikator Tab
          Stack(
            children: [
              // Garis abu-abu panjang di bawah
              Container(
                height: 2,
                width: double.infinity,
                color: const Color(0xFFE5E7EB),
              ),

              // Garis hijau aktif
              AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: _selectedTabIndex == 0
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  child: Container(
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: AppColors.mainGreen,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Herb Bookmark List (Tab 1) -------------------------------------------

  Widget _buildHerbBookmarkList() {
    final activeList =
        _herbBookmarks.where((item) => item.isBookmarked).toList();

    if (activeList.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.bookmark_border_rounded,
                  size: 48,
                  color: AppColors.bodyText.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada daun herbal yang disimpan',
                  style: AppTypography.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final herb = activeList[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppCard.type3(
              title: herb.name,
              subtitle: herb.latinName,
              imageUrl: herb.imageUrl,
              tags: herb.tags,
              isBookmarked: herb.isBookmarked,
              onBookmarkTap: () => _toggleHerbBookmark(herb.id),
              onArrowTap: () {
                // Aksi membuka detail tanaman
              },
            ),
          );
        },
        childCount: activeList.length,
      ),
    );
  }

  // --- Article Bookmark List (Tab 2) ----------------------------------------

  Widget _buildArticleBookmarkList() {
    final activeList =
        _articleBookmarks.where((item) => item.isBookmarked).toList();

    if (activeList.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.article_outlined,
                  size: 48,
                  color: AppColors.bodyText.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada artikel yang disimpan',
                  style: AppTypography.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final article = activeList[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppCard.type4(
              title: article.title,
              category: article.category,
              authorName: article.authorName,
              imageUrl: article.imageUrl,
              timeAgo: article.timeAgo,
              isBookmarked: article.isBookmarked,
              onBookmarkTap: () => _toggleArticleBookmark(article.id),
              onTap: () {
                context.push(
                  '/artikel/detail',
                  extra: ArticleItem(
                    id: article.id,
                    title: article.title,
                    category: article.category,
                    authorName: article.authorName,
                    imageUrl: article.imageUrl,
                    timeAgo: article.timeAgo,
                    isBookmarked: article.isBookmarked,
                  ),
                );
              },
            ),
          );
        },
        childCount: activeList.length,
      ),
    );
  }
}

// --- Data Models & Sample Data -----------------------------------------------

class _BookmarkedHerb {
  final String id;
  final String name;
  final String latinName;
  final List<String> tags;
  final String imageUrl;
  final bool isBookmarked;

  const _BookmarkedHerb({
    required this.id,
    required this.name,
    required this.latinName,
    required this.tags,
    required this.imageUrl,
    this.isBookmarked = true,
  });

  _BookmarkedHerb copyWith({
    bool? isBookmarked,
  }) {
    return _BookmarkedHerb(
      id: id,
      name: name,
      latinName: latinName,
      tags: tags,
      imageUrl: imageUrl,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

class _BookmarkedArticle {
  final String id;
  final String title;
  final String category;
  final String authorName;
  final String timeAgo;
  final String imageUrl;
  final bool isBookmarked;

  const _BookmarkedArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.authorName,
    required this.timeAgo,
    required this.imageUrl,
    this.isBookmarked = true,
  });

  _BookmarkedArticle copyWith({
    bool? isBookmarked,
  }) {
    return _BookmarkedArticle(
      id: id,
      title: title,
      category: category,
      authorName: authorName,
      timeAgo: timeAgo,
      imageUrl: imageUrl,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

// Sesuai dengan Gambar 1: Daun Mint, Daun Ganja, Daun Sirih
final List<_BookmarkedHerb> _initialHerbBookmarks = [
  const _BookmarkedHerb(
    id: 'h1',
    name: 'Daun Mint',
    latinName: 'Mentha piperita L.',
    tags: ['Antioksidan', 'Superfood', 'Antivirus', 'Aroma Segar'],
    imageUrl:
        'https://images.unsplash.com/photo-1628556270448-4d4e4148e1b1?w=400&auto=format&fit=crop&q=80',
    isBookmarked: true,
  ),
  const _BookmarkedHerb(
    id: 'h2',
    name: 'Daun Ganja',
    latinName: 'Cannabis sativa.',
    tags: ['Antioksidan', 'Superfood', 'Antivirus', 'Aroma Segar'],
    imageUrl:
        'https://images.unsplash.com/photo-1603909223429-69bb7101f420?w=400&auto=format&fit=crop&q=80',
    isBookmarked: true,
  ),
  const _BookmarkedHerb(
    id: 'h3',
    name: 'Daun Sirih',
    latinName: 'Piper betle L.',
    tags: ['Antioksidan', 'Superfood', 'Antivirus', 'Aroma Segar'],
    imageUrl:
        'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&auto=format&fit=crop&q=80',
    isBookmarked: true,
  ),
];

// Sesuai dengan Gambar 2: Waspadai Gejala Awal Serangan Jantung Sedini Mungkin
final List<_BookmarkedArticle> _initialArticleBookmarks = [
  const _BookmarkedArticle(
    id: 'a1',
    title: 'Waspadai Gejala Awal Serangan Jantung Sedini Mungkin',
    category: 'Tips Dokter',
    authorName: 'dr. Daana Hafidhil Islam S.Pk, M.Si.',
    timeAgo: '8 Menit Lalu',
    imageUrl:
        'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=400&auto=format&fit=crop&q=80',
    isBookmarked: true,
  ),
];

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/features/bookmark/providers/bookmark_provider.dart';
import 'package:herbscan/shared/components/cards/app_cards.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/inputs/app_search_bar.dart';
import 'package:herbscan/shared/components/navigation/app_bottom_bar.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';
import '../models/article_item.dart';
import '../providers/article_provider.dart';

class ArtikelPage extends ConsumerStatefulWidget {
  final bool showBottomBar;

  const ArtikelPage({super.key, this.showBottomBar = true});

  @override
  ConsumerState<ArtikelPage> createState() => _ArtikelPageState();
}

class _ArtikelPageState extends ConsumerState<ArtikelPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Terbaru';

  // Data Tahukah Kamu (statis, bukan artikel dari API)
  final List<Map<String, dynamic>> _didYouKnowList = [
    {
      'icon': Icons.device_thermostat_rounded,
      'title': 'Suhu Ideal Seduhan',
      'body':
          'Jangan gunakan air mendidih 100°C untuk daun kelor. Suhu terbaik adalah 70°C–80°C agar flavonoid & vitamin C tidak terdenaturasi.',
    },
    {
      'icon': Icons.auto_awesome_rounded,
      'title': 'Efek Sinergis Herbal',
      'body':
          'Khasiat imunomodulator Phyllanthus niruri meningkat signifikan bila dikombinasikan dengan rimpang temulawak.',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleArticleBookmark(ArticleItem item) {
    ref.read(bookmarkProvider.notifier).toggleArticleBookmark(item);
  }

  List<String> _categoriesFor(List<ArticleItem> articles) {
    final categories = <String>{};
    for (final article in articles) {
      final category = article.category.trim();
      if (category.isNotEmpty) categories.add(category);
    }
    return ['Terbaru', ...categories];
  }

  ArticleItem _pickFeatured(List<ArticleItem> articles) {
    return articles.firstWhere(
      (article) => article.isFeatured,
      orElse: () => articles.first,
    );
  }

  List<ArticleItem> _filterArticles(
    List<ArticleItem> articles,
    ArticleItem featured,
    String category,
  ) {
    final query = _searchQuery.toLowerCase();
    return articles.where((item) {
      if (item.id == featured.id) return false;
      final matchesCategory = category == 'Terbaru' ||
          item.category.toLowerCase().contains(category.toLowerCase());
      final matchesSearch = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.authorName.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  bool _shouldShowFeatured(ArticleItem featured, String category) {
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      return featured.title.toLowerCase().contains(query) ||
          featured.description.toLowerCase().contains(query) ||
          featured.authorName.toLowerCase().contains(query);
    }
    if (category == 'Terbaru') return true;
    return featured.category.toLowerCase().contains(category.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final articlesAsync = ref.watch(articlesProvider);
    final articles = articlesAsync.maybeWhen(
      data: (items) => items,
      orElse: () => const <ArticleItem>[],
    );
    final categories = _categoriesFor(articles);
    final activeCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'Terbaru';
    final featured = articles.isEmpty ? null : _pickFeatured(articles);
    final filtered = featured == null
        ? const <ArticleItem>[]
        : _filterArticles(articles, featured, activeCategory);
    final showFeatured =
        featured != null && _shouldShowFeatured(featured, activeCategory);

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Stack(
          children: [
            // 1. Header Hero Banner (Edge-to-Edge)
            _buildHeroHeader(),

            // 2. Konten Utama Terbungkus Card Putih Rounded (File 2)
            Padding(
              padding: const EdgeInsets.only(top: 245),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFFBFBFB),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                ),
                padding: const EdgeInsets.only(top: 20),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: MediaQuery.sizeOf(context).width * 0.90,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search Bar dari Shared Component
                        AppSearchBar(
                          controller: _searchController,
                          hintText:
                              'Cari fakta ilmiah, riset, atau tips kesehatan',
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val.trim();
                            });
                          },
                          onClear: () {
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        ),

                        const SizedBox(height: 16),

                        // Kategori Pills / Chips
                        _buildCategoryPills(categories, activeCategory),

                        const SizedBox(height: 20),

                        // Kartu Artikel Utama (Card Tipe 2)
                        if (articlesAsync.isLoading)
                          _buildArticleLoadingCard()
                        else if (articlesAsync.hasError)
                          _buildArticleErrorCard()
                        else if (featured != null && showFeatured) ...[
                          AppCard.type2(
                            title: featured.title,
                            description: featured.description,
                            imageUrl: featured.imageUrl,
                            authorName: featured.authorName,
                            authorInitials: featured.authorInitials,
                            timeAgo: featured.timeAgo,
                            isBookmarked: ref
                                .watch(bookmarkProvider)
                                .isArticleBookmarked(featured.id),
                            onBookmarkTap: () =>
                                _toggleArticleBookmark(featured),
                            onTap: () {
                              context.push(
                                '/artikel/detail',
                                extra: featured,
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Seksi "Tahukah Kamu?"
                        _buildDidYouKnowSection(),

                        const SizedBox(height: 24),

                        // Seksi "Artikel Pilihan" (Card Tipe 4)
                        _buildFeaturedArticlesSection(
                          filtered,
                          articlesAsync,
                        ),

                        // Jarak bawah agar kartu pas di atas floating bottom bar
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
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
                    currentIndex: 2, // Tab ke-3: Artikel aktif
                    onTap: (index) {
                      if (index == 0) {
                        context.go('/dashboard');
                      } else if (index == 1) {
                        context.go('/katalog');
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

  // ===========================================================================
  // 1. Header Hero Banner
  // ===========================================================================
  Widget _buildHeroHeader() {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Stack(
      children: [
        // Background Image Wanita & Makanan Sehat
        SizedBox(
          height: 275,
          width: screenWidth,
          child: Image.network(
            'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=1200&auto=format&fit=crop&q=80',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: const Color(0xFF1E293B));
            },
          ),
        ),

        // Gradient Overlay (Gelap di kiri-atas untuk keterbacaan teks maksimal)
        Container(
          height: 275,
          width: screenWidth,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.black.withValues(alpha: 0.82),
                Colors.black.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0.15),
              ],
            ),
          ),
        ),

        // Teks Header
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 92, 20, 20),
            child: SizedBox(
              width: screenWidth * 0.72,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Temukan Edukasi Menarik\nTentang Kesehatan',
                    style: AppTypography.plusJakartaSans(
                      fontSize: 19.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Fakta ilmiah, riset, dan tips kesehatan alami terpercaya langsung dari para botanis & farmakolog.',
                    style: AppTypography.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 2. Kategori Filter Pills
  // ===========================================================================
  Widget _buildArticleLoadingCard() {
    return Column(
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F1),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildArticleErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEFF2)),
      ),
      child: Column(
        children: [
          Text(
            'Gagal memuat artikel.',
            textAlign: TextAlign.center,
            style: AppTypography.plusJakartaSans(
              fontSize: 13,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => ref.invalidate(articlesProvider),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPills(
    List<String> categories,
    String activeCategory,
  ) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat == activeCategory;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = cat;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.chipActiveBg
                    : const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: AppTypography.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // 3. Seksi "Tahukah Kamu?"
  // ===========================================================================
  Widget _buildDidYouKnowSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul Seksi dengan Icon Lampu
        Row(
          children: [
            const Icon(
              Icons.lightbulb_outline_rounded,
              color: AppColors.titleText,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              'Tahukah Kamu?',
              style: AppTypography.plusJakartaSans(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: AppColors.titleText,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Carousel / Horizontal Scroll Cards
        SizedBox(
          height: 156,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _didYouKnowList.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = _didYouKnowList[index];
              return Container(
                width: 250,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1FBF0),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFBFE3B4),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon & Judul
                    Row(
                      children: [
                        Icon(
                          item['icon'] as IconData,
                          size: 20,
                          color: AppColors.titleText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.titleText,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Isi Fakta
                    Expanded(
                      child: Text(
                        item['body'] as String,
                        style: AppTypography.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF475569),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 4. Seksi "Artikel Pilihan" (Card Tipe 4)
  // ===========================================================================
  Widget _buildFeaturedArticlesSection(
    List<ArticleItem> list,
    AsyncValue<List<ArticleItem>> articlesAsync,
  ) {
    if (articlesAsync.isLoading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Artikel Pilihan',
            style: AppTypography.plusJakartaSans(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.titleText,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < 2; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Container(
              height: 110,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F1),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Artikel Pilihan',
          style: AppTypography.plusJakartaSans(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: AppColors.titleText,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 14),

        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Tidak ada artikel yang sesuai pencarian.',
                style: AppTypography.plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final art = list[index];
              final isBookmarked =
                  ref.watch(bookmarkProvider).isArticleBookmarked(art.id);
              return AppCard.type4(
                title: art.title,
                category: art.category,
                authorName: art.authorName,
                imageUrl: art.imageUrl,
                timeAgo: art.timeAgo,
                isBookmarked: isBookmarked,
                onBookmarkTap: () => _toggleArticleBookmark(art),
                onTap: () {
                  context.push('/artikel/detail', extra: art);
                },
              );
            },
          ),
      ],
    );
  }
}

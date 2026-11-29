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

  final List<String> _categories = [
    'Terbaru',
    'Fakta Ilmiah',
    'Hasil Riset',
    'Tips Kesehatan',
  ];

  // Artikel Utama (Card Tipe 2)
  late ArticleItem _featuredArticle;

  // Daftar Artikel Pilihan (Card Tipe 4)
  late List<ArticleItem> _articles;

  // Data Tahukah Kamu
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
  void initState() {
    super.initState();

    _featuredArticle = const ArticleItem(
      id: 'featured_1',
      title:
          'Potensi Senyawa Flavonoid Pegagan dalam Regenerasi Sel Otak dan Penuaan Dini',
      description:
          'Kajian preklinis terbaru membuktikan ekstrak terstandar asiatikosida memicu neurogenesis serta memperkuat daya ingat spasial secara signifikan tanpa efek samping hepatotoksik.',
      category: 'Fakta Ilmiah',
      authorName: 'dr. Burhanuddin Ihsan S.Pk, M.Si.',
      authorInitials: 'BI',
      imageUrl:
          'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=800&auto=format&fit=crop&q=80',
      timeAgo: '8 Menit Lalu',
      isBookmarked: false,
      isFeatured: true,
      content:
          'Tanaman pegagan (*Centella asiatica*) telah lama dikenal dalam pengobatan tradisional Nusantara dan Ayurveda. **Kajian preklinis terbaru** membuktikan bahwa ekstrak terstandar yang kaya akan senyawa *asiatikosida* dan *madekasosida* memicu **neurogenesis** pada hippocampus otak.\n\n'
          'Senyawa flavonoid aktif pada pegagan berperan sebagai antioksidan kuat yang melindungi membran sel neuron dari stres oksidatif dan penumpukan plak amiloid-beta. Hal ini memperlambat proses penuaan dini sel otak dan membantu meningkatkan konsentrasi secara signifikan.\n\n'
          '> Catatan Dokter: Penggunaan herbal pegagan sebaiknya dikonsumsi dengan dosis terukur (300-500 mg ekstrak kering per hari) dan diseduh dengan air bersuhu 70°C–80°C agar kandungan bioaktif tidak rusak.',
    );

    _articles = [
      const ArticleItem(
        id: 'art_1',
        title: 'Waspadai Gejala Awal Serangan Jantung Sedini Mungkin',
        category: 'Tips Dokter',
        authorName: 'dr. Burhanuddin Ihsan S.Pk, M.Si.',
        imageUrl:
            'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=800&auto=format&fit=crop&q=80',
        timeAgo: '8 Menit Lalu',
        isBookmarked: false,
        content:
            'lorem ipsum dolor sit amet consectetur adipiscing elit id fugiat et voluptas quis quidem accusamus voluptas eum nihil quod occaecat esse ducimus placeat cupidatat quod quibusdam blanditiis minus veniam eos ullamco facere quo labore mollit facilis distinctio quis minus tempor blanditiis qui qui in quo omnis cumque assumenda nihil quo eligendi et atque autem dolore laborum sunt proident qui pariatur odio quis ducimus tempor dolore pariatur excepturi facilis in sint sit irure non pariatur ut iusto ea occaecat incididunt ut nulla et quidem et nam veniam id maxime non ut proident irure quis consequat velit occaecat in cumque temporibus dolor\n\n'
            'lorem ipsum dolor sit amet consectetur adipiscing elit id fugiat et voluptas quis quidem accusamus voluptas eum nihil quod occaecat esse ducimus placeat cupidatat quod quibusdam blanditiis minus veniam eos ullamco facere quo labore mollit facilis distinctio quis minus tempor blanditiis qui qui in quo omnis cumque assumenda nihil quo eligendi et atque autem dolore laborum sunt proident qui pariatur odio quis ducimus tempor dolore pariatur excepturi facilis in sint sit irure non pariatur ut iusto ea occaecat incididunt ut nulla et quidem et nam veniam id maxime non ut proident irure quis consequat velit occaecat in cumque temporibus dolor',
      ),
      const ArticleItem(
        id: 'art_2',
        title: 'UNS Solo Jadi Pusat Pengembangan Obat Herbal',
        category: 'Uji Klinis',
        authorName: 'Prof. Dr. dr. Hartono, M.Si.',
        imageUrl:
            'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800&auto=format&fit=crop&q=80',
        timeAgo: '3 Hari Lalu',
        isBookmarked: false,
        content:
            'Universitas Sebelas Maret (UNS) Surakarta secara resmi diresmikan sebagai pusat riset dan hilirisasi fitofarmaka unggulan di Indonesia. Fasilitas ini menggabungkan uji in vitro, uji in vivo, hingga tahap **uji klinis fase III**.\n\n'
            'Riset difokuskan pada standarisasi ekstrak rimpang herbal asli nusantara seperti **Curcuma xanthorrhiza** (temulawak) dan **Zingiber officinale** (jahe merah) guna menghasilkan fitofarmaka berdaya saing global.',
      ),
      const ArticleItem(
        id: 'art_3',
        title: 'UNS Solo Jadi Pusat Pengembangan Obat Herbal',
        category: 'Uji Klinis',
        authorName: 'Prof. Dr. dr. Hartono, M.Si.',
        imageUrl:
            'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&auto=format&fit=crop&q=80',
        timeAgo: '3 Hari Lalu',
        isBookmarked: false,
        content:
            'Pengembangan obat herbal terstandar membutuhkan sinergi multi-disiplin antara farmakologi, bioteknologi, dan dunia klinis modern. Melalui standarisasi senyawa bioaktif, herbal Indonesia siap menjadi alternatif terapi primer.',
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleFeaturedBookmark() {
    ref.read(bookmarkProvider.notifier).toggleArticleBookmark(_featuredArticle);
  }

  void _toggleArticleBookmark(ArticleItem item) {
    ref.read(bookmarkProvider.notifier).toggleArticleBookmark(item);
  }

  List<ArticleItem> get _filteredArticles {
    return _articles.where((item) {
      final matchesCategory =
          _selectedCategory == 'Terbaru' ||
          item.category.toLowerCase().contains(
            _selectedCategory.toLowerCase(),
          ) ||
          (_selectedCategory == 'Tips Kesehatan' &&
              item.category.toLowerCase().contains('tips'));
      final matchesSearch =
          _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.authorName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  bool get _shouldShowFeatured {
    if (_searchQuery.isNotEmpty) {
      return _featuredArticle.title.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          _featuredArticle.description.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          _featuredArticle.authorName.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
    }
    if (_selectedCategory == 'Terbaru') return true;
    return _featuredArticle.category.toLowerCase().contains(
      _selectedCategory.toLowerCase(),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                        _buildCategoryPills(),

                        const SizedBox(height: 20),

                        // Kartu Artikel Utama (Card Tipe 2)
                        if (_shouldShowFeatured) ...[
                          AppCard.type2(
                            title: _featuredArticle.title,
                            description: _featuredArticle.description,
                            imageUrl: _featuredArticle.imageUrl,
                            authorName: _featuredArticle.authorName,
                            authorInitials: _featuredArticle.authorInitials,
                            timeAgo: _featuredArticle.timeAgo,
                            isBookmarked: ref
                                .watch(bookmarkProvider)
                                .isArticleBookmarked(_featuredArticle.id),
                            onBookmarkTap: _toggleFeaturedBookmark,
                            onTap: () {
                              context.push('/artikel/detail', extra: _featuredArticle);
                            },
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Seksi "Tahukah Kamu?"
                        _buildDidYouKnowSection(),

                        const SizedBox(height: 24),

                        // Seksi "Artikel Pilihan" (Card Tipe 4)
                        _buildFeaturedArticlesSection(),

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
  Widget _buildCategoryPills() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = cat == _selectedCategory;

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
  Widget _buildFeaturedArticlesSection() {
    final list = _filteredArticles;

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

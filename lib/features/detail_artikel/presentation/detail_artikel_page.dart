import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../bookmark/providers/bookmark_provider.dart';
import '../../artikel/models/article_item.dart';
import 'widgets/detail_artikel_bottom_bar.dart';
import 'widgets/detail_artikel_content.dart';
import 'widgets/detail_artikel_header.dart';
import 'widgets/detail_artikel_image.dart';

/// Halaman Detail Artikel
/// Memuat detail artikel dengan judul artikel, gambar, dan isi artikel yang
/// dapat memproses special text (bold, italic, highlight, bullet, callout, dll).
/// Tampilan dan komponen terbagi menjadi widget terpisah di presentation/widgets
/// seperti pada fitur katalog.
class DetailArtikelPage extends ConsumerStatefulWidget {
  final ArticleItem? article;
  final String? articleId;
  final bool showBottomBar;

  const DetailArtikelPage({
    super.key,
    this.article,
    this.articleId,
    this.showBottomBar = true,
  });

  @override
  ConsumerState<DetailArtikelPage> createState() => _DetailArtikelPageState();
}

class _DetailArtikelPageState extends ConsumerState<DetailArtikelPage> {
  late ArticleItem _article;

  // Default artikel bawaan sesuai visual mockup (Waspadai Gejala Awal Serangan Jantung)
  static const ArticleItem _defaultArticle = ArticleItem(
    id: 'art_1',
    title: 'Waspadai Gejala Awal Serangan\nJantung Sedini Mungkin',
    category: 'Tips Dokter',
    authorName: 'dr. Burhanuddin Ihsan S.Pk, M.Si.',
    imageUrl:
        'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=800&auto=format&fit=crop&q=80',
    timeAgo: '8 Menit Lalu',
    isBookmarked: false,
    content:
        'lorem ipsum dolor sit amet consectetur adipiscing elit id fugiat et voluptas quis quidem accusamus voluptas eum nihil quod occaecat esse ducimus placeat cupidatat quod quibusdam blanditiis minus veniam eos ullamco facere quo labore mollit facilis distinctio quis minus tempor blanditiis qui qui in quo omnis cumque assumenda nihil quo eligendi et atque autem dolore laborum sunt proident qui pariatur odio quis ducimus tempor dolore pariatur excepturi facilis in sint sit irure non pariatur ut iusto ea occaecat incididunt ut nulla et quidem et nam veniam id maxime non ut proident irure quis consequat velit occaecat in cumque temporibus dolor\n\n'
        'lorem ipsum dolor sit amet consectetur adipiscing elit id fugiat et voluptas quis quidem accusamus voluptas eum nihil quod occaecat esse ducimus placeat cupidatat quod quibusdam blanditiis minus veniam eos ullamco facere quo labore mollit facilis distinctio quis minus tempor blanditiis qui qui in quo omnis cumque assumenda nihil quo eligendi et atque autem dolore laborum sunt proident qui pariatur odio quis ducimus tempor dolore pariatur excepturi facilis in sint sit irure non pariatur ut iusto ea occaecat incididunt ut nulla et quidem et nam veniam id maxime non ut proident irure quis consequat velit occaecat in cumque temporibus dolor',
  );

  @override
  void initState() {
    super.initState();
    _initArticle();
  }

  @override
  void didUpdateWidget(covariant DetailArtikelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.article != widget.article ||
        oldWidget.articleId != widget.articleId) {
      _initArticle();
    }
  }

  void _initArticle() {
    if (widget.article != null) {
      _article = widget.article!;
    } else if (widget.articleId != null) {
      _article = _findArticleById(widget.articleId!) ?? _defaultArticle;
    } else {
      _article = _defaultArticle;
    }
  }

  ArticleItem? _findArticleById(String id) {
    final list = [
      _defaultArticle,
      const ArticleItem(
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
        content:
            'Tanaman pegagan (*Centella asiatica*) telah lama dikenal dalam pengobatan tradisional Nusantara dan Ayurveda. **Kajian preklinis terbaru** membuktikan bahwa ekstrak terstandar yang kaya akan senyawa *asiatikosida* dan *madekasosida* memicu **neurogenesis** pada hippocampus otak.\n\n'
            'Senyawa flavonoid aktif pada pegagan berperan sebagai antioksidan kuat yang melindungi membran sel neuron dari stres oksidatif dan penumpukan plak amiloid-beta. Hal ini memperlambat proses penuaan dini sel otak dan membantu meningkatkan konsentrasi secara signifikan.\n\n'
            '> Catatan Dokter: Penggunaan herbal pegagan sebaiknya dikonsumsi dengan dosis terukur (300-500 mg ekstrak kering per hari) dan diseduh dengan air bersuhu 70°C–80°C agar kandungan bioaktif tidak rusak.',
      ),
      const ArticleItem(
        id: 'art_2',
        title: 'UNS Solo Jadi Pusat Pengembangan Obat Herbal',
        category: 'Uji Klinis',
        authorName: 'Prof. Dr. dr. Hartono, M.Si.',
        imageUrl:
            'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800&auto=format&fit=crop&q=80',
        timeAgo: '3 Hari Lalu',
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
        content:
            'Pengembangan obat herbal terstandar membutuhkan sinergi multi-disiplin antara farmakologi, bioteknologi, dan dunia klinis modern. Melalui standarisasi senyawa bioaktif, herbal Indonesia siap menjadi alternatif terapi primer.',
      ),
    ];

    try {
      return list.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/artikel');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final contentWidth = screenWidth * 0.90;

    // Bersihkan judul jika ada newline berlebih
    final cleanTitle = _article.title.replaceAll(RegExp(r'\s+'), ' ').trim();

    final articleContent = (_article.content != null && _article.content!.trim().isNotEmpty)
        ? _article.content!
        : _defaultArticle.content!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFBFBFB),
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            // ===================================================================
            // WRAPPER 90% WIDTH:
            // Membatasi lebar seluruh elemen halaman detail artikel menjadi 90% layar,
            // sedangkan semua komponen di dalamnya tetap mengisi width 100% wrapper.
            // ===================================================================
            child: SizedBox(
              width: contentWidth,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Jarak di atas judul
                    const SizedBox(height: 64),

                    // Header (Tombol Back & Judul Artikel & Bookmark)
                    DetailArtikelHeader(
                      title: cleanTitle,
                      onBack: _handleBack,
                      isBookmarked: ref
                          .watch(bookmarkProvider)
                          .isArticleBookmarked(_article.id),
                      onBookmarkTap: () {
                        ref
                            .read(bookmarkProvider.notifier)
                            .toggleArticleBookmark(_article);
                      },
                    ),

                    const SizedBox(height: 32),

                    // Gambar Cover Artikel
                    DetailArtikelImage(imageUrl: _article.imageUrl),

                    const SizedBox(height: 20),

                    // Isi Artikel yang memproses Special Text
                    DetailArtikelContent(content: articleContent),

                    // Ruang scroll agar baris teks terbawah tidak tertutup floating AppBottomBar
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Floating Navbar HerbScan dengan background gradient
        bottomNavigationBar:
            widget.showBottomBar ? const DetailArtikelBottomBar() : null,
      ),
    );
  }
}

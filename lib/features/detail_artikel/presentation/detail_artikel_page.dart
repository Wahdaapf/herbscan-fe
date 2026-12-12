import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../bookmark/providers/bookmark_provider.dart';
import '../../artikel/models/article_item.dart';
import '../../artikel/providers/article_provider.dart';
import '../../../shared/components/colors/app_colors.dart';
import 'widgets/detail_artikel_bottom_bar.dart';
import 'widgets/detail_artikel_content.dart';
import 'widgets/detail_artikel_header.dart';
import 'widgets/detail_artikel_image.dart';
import 'widgets/detail_artikel_source_link.dart';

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
  static const ArticleItem _defaultArticle = ArticleItem(
    id: '',
    title: 'Artikel Herbal',
    category: '',
    authorName: '',
    imageUrl: '',
    timeAgo: '',
    content: '',
  );

  ArticleItem? _apiArticle;
  bool _isLoading = false;
  String? _error;

  ArticleItem get _article => widget.article ?? _apiArticle ?? _defaultArticle;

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
    _apiArticle = null;
    _error = null;
    _isLoading = false;

    if (widget.article != null) return;
    final id = widget.articleId;
    if (id != null && id.isNotEmpty) {
      _isLoading = true;
      _loadArticle(id);
    }
  }

  Future<void> _loadArticle(String id) async {
    try {
      final article = await ref.read(articleDetailProvider(id).future);
      if (!mounted || widget.articleId != id) return;
      setState(() {
        _apiArticle = article;
        _isLoading = false;
        _error = article == null ? 'Artikel tidak ditemukan.' : null;
      });
    } catch (e) {
      if (!mounted || widget.articleId != id) return;
      setState(() {
        _isLoading = false;
        _error = 'Gagal memuat artikel. Periksa koneksi lalu coba lagi.';
      });
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/artikel');
    }
  }

  Widget _buildStatusScaffold({bool loading = false, String? error}) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: _handleBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.titleText,
                  size: 24,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: loading
                    ? const CircularProgressIndicator(
                        color: AppColors.mainGreen,
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.article_outlined,
                              size: 48,
                              color: AppColors.mutedText,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              error ?? 'Artikel tidak ditemukan.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                final id = widget.articleId;
                                if (id == null || id.isEmpty) return;
                                setState(() {
                                  _isLoading = true;
                                  _error = null;
                                });
                                _loadArticle(id);
                              },
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomBar
          ? const DetailArtikelBottomBar()
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildStatusScaffold(loading: true);
    if (_error != null) return _buildStatusScaffold(error: _error);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final contentWidth = screenWidth * 0.90;

    // Bersihkan judul jika ada newline berlebih
    final cleanTitle = _article.title.replaceAll(RegExp(r'\s+'), ' ').trim();

    final articleContent =
        (_article.content != null && _article.content!.trim().isNotEmpty)
        ? _article.content!
        : _article.description;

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

                    if (_article.sourceUrl.trim().isNotEmpty) ...[
                      const SizedBox(height: 24),
                      DetailArtikelSourceLink(
                        url: _article.sourceUrl,
                        sourceName: _article.sourceName,
                      ),
                    ],

                    // Ruang scroll agar baris teks terbawah tidak tertutup floating AppBottomBar
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Floating Navbar HerbScan dengan background gradient
        bottomNavigationBar: widget.showBottomBar
            ? const DetailArtikelBottomBar()
            : null,
      ),
    );
  }
}

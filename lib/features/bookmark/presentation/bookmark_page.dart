import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/features/bookmark/providers/bookmark_provider.dart';
import 'package:herbscan/shared/components/cards/app_cards.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/navigation/app_bottom_bar.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';

class BookmarkPage extends ConsumerStatefulWidget {
  final bool showBottomBar;

  const BookmarkPage({
    super.key,
    this.showBottomBar = true,
  });

  @override
  ConsumerState<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends ConsumerState<BookmarkPage> {
  // 0: Daun Herbal, 1: Artikel
  int _selectedTabIndex = 0;
  PageController? _pageController;

  PageController get _controller =>
      _pageController ??= PageController(initialPage: _selectedTabIndex);

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedTabIndex);
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_selectedTabIndex == index) return;
    setState(() => _selectedTabIndex = index);
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final contentWidth = screenWidth * 0.90;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Header Judul: "Bookmark" (90% width)
            SizedBox(
              width: contentWidth,
              child: Text(
                'Bookmark',
                textAlign: TextAlign.center,
                style: AppTypography.h2.copyWith(
                  color: AppColors.black,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Tab Bar: "Daun Herbal" & "Artikel" (90% width)
            SizedBox(
              width: contentWidth,
              child: _buildTabBar(),
            ),

            const SizedBox(height: 16),

            // Konten Swipeable PageView (Swipe ke kiri atau kanan)
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  if (_selectedTabIndex != index) {
                    setState(() => _selectedTabIndex = index);
                  }
                },
                children: [
                  // Tab 0: Daun Herbal
                  _KeepAliveWrapper(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: contentWidth,
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          slivers: [
                            _buildHerbBookmarkList(),
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 120),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Tab 1: Artikel
                  _KeepAliveWrapper(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: contentWidth,
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          slivers: [
                            _buildArticleBookmarkList(),
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 120),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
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
                  onTap: () => _onTabTapped(0),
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
                  onTap: () => _onTabTapped(1),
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

              // Garis hijau aktif yang bergerak halus mengikuti swipe / drag
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  double page = _selectedTabIndex.toDouble();
                  if (_controller.hasClients &&
                      _controller.position.hasContentDimensions) {
                    page = _controller.page ?? _selectedTabIndex.toDouble();
                  }
                  // Map page (0.0 .. 1.0) ke range alignment (-1.0 .. 1.0)
                  final alignmentX = (page * 2.0) - 1.0;

                  return Align(
                    alignment: Alignment(alignmentX.clamp(-1.0, 1.0), 0.0),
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
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Herb Bookmark List (Tab 1) -------------------------------------------

  Widget _buildHerbBookmarkList() {
    final herbBookmarks = ref.watch(bookmarkProvider).bookmarkedHerbs;

    if (herbBookmarks.isEmpty) {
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
          final herb = herbBookmarks[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppCard.type3(
              title: herb.name,
              subtitle: herb.latinName,
              imageUrl: herb.catalogImageUrl,
              tags: herb.tags,
              isBookmarked: true,
              onBookmarkTap: () {
                ref.read(bookmarkProvider.notifier).toggleHerbBookmark(herb);
              },
              onArrowTap: () {
                context.push(
                  '/katalog/detail/${herb.classId}',
                  extra: herb,
                );
              },
            ),
          );
        },
        childCount: herbBookmarks.length,
      ),
    );
  }

  // --- Article Bookmark List (Tab 2) ----------------------------------------

  Widget _buildArticleBookmarkList() {
    final articleBookmarks = ref.watch(bookmarkProvider).bookmarkedArticles;

    if (articleBookmarks.isEmpty) {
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
          final article = articleBookmarks[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppCard.type4(
              title: article.title,
              category: article.category,
              authorName: article.authorName,
              imageUrl: article.imageUrl,
              timeAgo: article.timeAgo,
              isBookmarked: true,
              onBookmarkTap: () {
                ref
                    .read(bookmarkProvider.notifier)
                    .toggleArticleBookmark(article);
              },
              onTap: () {
                context.push(
                  '/artikel/detail',
                  extra: article,
                );
              },
            ),
          );
        },
        childCount: articleBookmarks.length,
      ),
    );
  }
}

/// Helper wrapper agar posisi scroll masing-masing tab tidak ter-reset saat di-swipe
class _KeepAliveWrapper extends StatefulWidget {
  final Widget child;
  const _KeepAliveWrapper({required this.child});

  @override
  State<_KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<_KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

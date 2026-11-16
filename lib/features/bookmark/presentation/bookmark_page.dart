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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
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
              imageUrl: herb.imageUrl,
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

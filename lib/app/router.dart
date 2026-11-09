import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/splash/presentation/splash_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/katalog/presentation/katalog_page.dart';
import '../features/bookmark/presentation/bookmark_page.dart';
import '../features/artikel/models/article_item.dart';
import '../features/artikel/presentation/artikel_page.dart';
import '../features/detail_artikel/presentation/detail_artikel_page.dart';
import '../features/detail_tanaman/presentation/detail_tanaman_page.dart';
import '../features/history/presentation/history_page.dart';
import '../features/katalog/models/herb_item.dart';
import '../features/scan/presentation/scan_page.dart';
import '../shared/components/navigation/app_bottom_bar.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // 1. Rute Layar Penuh (Di luar Shell / Tanpa Bottom Bar)
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => const ScanPage(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: '/artikel/detail',
        builder: (context, state) {
          final article = state.extra as ArticleItem?;
          final id = state.uri.queryParameters['id'];
          return DetailArtikelPage(article: article, articleId: id);
        },
      ),
      GoRoute(
        path: '/katalog/detail/:class_id',
        builder: (context, state) {
          final classId = state.pathParameters['class_id'] ?? '';
          final plant = state.extra as HerbItem?;
          return DetailTanamanPage(
            classId: classId,
            initialPlant: plant,
          );
        },
      ),

      // 2. Shell SPA Tab (Dashboard, Katalog, Artikel, Bookmark)
      // Menggunakan StatefulShellRoute.indexedStack agar transisi antar tab instan
      // seperti Single Page Application (React) tanpa efek new page / slide.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            backgroundColor: const Color(0xFFFBFBFB),
            extendBody: true,
            body: navigationShell,
            bottomNavigationBar: Stack(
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
                    currentIndex: navigationShell.currentIndex,
                    onTap: (index) {
                      navigationShell.goBranch(
                        index,
                        initialLocation: index == navigationShell.currentIndex,
                      );
                    },
                    onScanTap: () => context.push('/scan'),
                  ),
                ),
              ],
            ),
          );
        },
        branches: [
          // Tab 0: Beranda (Dashboard)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) =>
                    const DashboardPage(showBottomBar: false),
              ),
            ],
          ),

          // Tab 1: Katalog
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/katalog',
                builder: (context, state) =>
                    const KatalogPage(showBottomBar: false),
              ),
            ],
          ),

          // Tab 2: Artikel
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/artikel',
                builder: (context, state) =>
                    const ArtikelPage(showBottomBar: false),
              ),
            ],
          ),

          // Tab 3: Bookmark (Tersimpan)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookmark',
                builder: (context, state) =>
                    const BookmarkPage(showBottomBar: false),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

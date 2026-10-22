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
import '../features/scan/presentation/scan_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/scan',
        builder: (context, state) => const ScanPage(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/katalog',
        builder: (context, state) => const KatalogPage(),
      ),
      GoRoute(
        path: '/artikel',
        builder: (context, state) => const ArtikelPage(),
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
        path: '/detail-artikel',
        builder: (context, state) {
          final article = state.extra as ArticleItem?;
          final id = state.uri.queryParameters['id'];
          return DetailArtikelPage(article: article, articleId: id);
        },
      ),
      GoRoute(
        path: '/bookmark',
        builder: (context, state) => const BookmarkPage(),
      ),
    ],
  );
});

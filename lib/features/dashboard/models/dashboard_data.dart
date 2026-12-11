import 'package:herbscan/features/artikel/models/article_item.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';

/// Statistik ringkas yang ditampilkan pada kartu beranda.
class DashboardSummary {
  final int plantsTotal;
  final int herbalPlantsTotal;
  final int articlesTotal;
  final int totalScans;
  final int scansToday;
  final int scansWeek;
  final int scansHerbal;
  final int uniquePlantsScanned;

  const DashboardSummary({
    required this.plantsTotal,
    required this.herbalPlantsTotal,
    required this.articlesTotal,
    required this.totalScans,
    required this.scansToday,
    required this.scansWeek,
    required this.scansHerbal,
    required this.uniquePlantsScanned,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;

    return DashboardSummary(
      plantsTotal: read('plants_total'),
      herbalPlantsTotal: read('herbal_plants_total'),
      articlesTotal: read('articles_total'),
      totalScans: read('total_scans'),
      scansToday: read('scans_today'),
      scansWeek: read('scans_week'),
      scansHerbal: read('scans_herbal'),
      uniquePlantsScanned: read('unique_plants_scanned'),
    );
  }

  static const DashboardSummary empty = DashboardSummary(
    plantsTotal: 0,
    herbalPlantsTotal: 0,
    articlesTotal: 0,
    totalScans: 0,
    scansToday: 0,
    scansWeek: 0,
    scansHerbal: 0,
    uniquePlantsScanned: 0,
  );
}

/// Data beranda lengkap dari `GET /api/dashboard`.
class DashboardData {
  final DashboardSummary summary;
  final List<HistoryItem> recentScans;
  final List<HerbItem> popularPlants;
  final List<ArticleItem> featuredArticles;
  final List<ArticleItem> latestArticles;
  final DateTime? generatedAt;

  const DashboardData({
    required this.summary,
    this.recentScans = const [],
    this.popularPlants = const [],
    this.featuredArticles = const [],
    this.latestArticles = const [],
    this.generatedAt,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) fromJson,
    ) {
      if (raw is! List) return <T>[];
      return raw
          .whereType<Map>()
          .map((item) => fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    final summaryJson = json['summary'];
    return DashboardData(
      summary: summaryJson is Map
          ? DashboardSummary.fromJson(Map<String, dynamic>.from(summaryJson))
          : DashboardSummary.empty,
      recentScans: parseList(json['recent_scans'], HistoryItem.fromScanJson),
      popularPlants: parseList(json['popular_plants'], HerbItem.fromJson),
      featuredArticles:
          parseList(json['featured_articles'], ArticleItem.fromJson),
      latestArticles:
          parseList(json['latest_articles'], ArticleItem.fromJson),
      generatedAt: DateTime.tryParse(json['generated_at']?.toString() ?? ''),
    );
  }

  /// Artikel untuk bagian "Artikel Pilihan" tanpa duplikasi.
  List<ArticleItem> get articleHighlights {
    final combined = <ArticleItem>[];
    final seen = <String>{};
    for (final article in [...featuredArticles, ...latestArticles]) {
      if (article.id.isEmpty || seen.add(article.id)) {
        combined.add(article);
      }
    }
    return combined;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/dashboard/models/dashboard_data.dart';

void main() {
  group('DashboardData', () {
    test('mem-parsing ringkasan, riwayat, tanaman, dan artikel', () {
      final data = DashboardData.fromJson({
        'generated_at': '2026-12-11T06:00:00Z',
        'summary': {
          'plants_total': 11,
          'herbal_plants_total': 10,
          'articles_total': 6,
          'total_scans': 4,
          'scans_today': 1,
          'scans_week': 3,
          'scans_herbal': 4,
          'unique_plants_scanned': 2,
        },
        'recent_scans': [
          {
            'id': 'scan_1',
            'plant_name': 'Jahe',
            'latin_name': 'Zingiber officinale',
            'confidence_percent': 91,
            'created_at': '2026-12-11T05:00:00Z',
            'benefits': ['Menghangatkan tubuh'],
          },
        ],
        'popular_plants': [
          {
            'class_id': 'jahe',
            'name': 'Jahe',
            'latin_name': 'Zingiber officinale',
            'image_url': 'http://localhost/static/plants/jahe.jpeg',
            'is_herbal': true,
            'scan_count': 2,
          },
        ],
        'featured_articles': [
          {
            'id': 'art_1',
            'title': 'Manfaat Jahe',
            'category': 'Fakta Ilmiah',
            'author_name': 'Admin',
            'image_url': 'http://localhost/static/articles/jahe.jpg',
            'is_featured': true,
          },
        ],
        'latest_articles': [
          {
            'id': 'art_1',
            'title': 'Manfaat Jahe',
            'category': 'Fakta Ilmiah',
            'author_name': 'Admin',
            'image_url': 'http://localhost/static/articles/jahe.jpg',
            'is_featured': true,
          },
          {
            'id': 'art_2',
            'title': 'Manfaat Kunyit',
            'category': 'Fakta Ilmiah',
            'author_name': 'Admin',
            'image_url': 'http://localhost/static/articles/kunyit.jpg',
          },
        ],
      });

      expect(data.summary.totalScans, 4);
      expect(data.summary.scansToday, 1);
      expect(data.summary.scansWeek, 3);
      expect(data.summary.uniquePlantsScanned, 2);
      expect(data.recentScans.single.plantName, 'Jahe');
      expect(data.recentScans.single.accuracy, '91%');
      expect(data.popularPlants.single.scanCount, 2);
      expect(data.articleHighlights.map((a) => a.id), ['art_1', 'art_2']);
      expect(data.generatedAt, isNotNull);
    });

    test('memberi nilai default aman saat field tidak lengkap', () {
      final data = DashboardData.fromJson(const {});
      expect(data.summary.totalScans, 0);
      expect(data.recentScans, isEmpty);
      expect(data.popularPlants, isEmpty);
      expect(data.articleHighlights, isEmpty);
    });
  });
}

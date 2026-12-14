import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/artikel/models/article_item.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('ArticleItem.fromJson', () {
    test('memparsing payload snake_case dari backend', () {
      final item = ArticleItem.fromJson({
        'id': 7,
        'title': 'Manfaat Jahe',
        'description': 'Jahe baik untuk imunitas.',
        'category': 'Imunitas',
        'author_name': 'Redaksi HerbScan',
        'author_initials': 'RH',
        'image_url': 'http://cdn.test/jahe.jpg',
        'time_ago': '2 Jam Lalu',
        'isBookmarked': true,
        'is_featured': true,
        'content': 'Isi lengkap artikel',
        'source_url': 'https://contoh.test/jahe',
        'source_name': 'Contoh',
      });

      expect(item.id, '7');
      expect(item.title, 'Manfaat Jahe');
      expect(item.description, 'Jahe baik untuk imunitas.');
      expect(item.category, 'Imunitas');
      expect(item.authorName, 'Redaksi HerbScan');
      expect(item.authorInitials, 'RH');
      expect(item.imageUrl, 'http://cdn.test/jahe.jpg');
      expect(item.timeAgo, '2 Jam Lalu');
      expect(item.isBookmarked, isTrue);
      expect(item.isFeatured, isTrue);
      expect(item.content, 'Isi lengkap artikel');
      expect(item.sourceUrl, 'https://contoh.test/jahe');
      expect(item.sourceName, 'Contoh');
    });

    test('memakai default untuk payload minimal', () {
      final item = ArticleItem.fromJson(const <String, dynamic>{});

      expect(item.id, '');
      expect(item.title, '');
      expect(item.description, '');
      expect(item.authorInitials, 'DH');
      expect(item.timeAgo, '8 Menit Lalu');
      expect(item.isBookmarked, isFalse);
      expect(item.isFeatured, isFalse);
      expect(item.content, isNull);
      expect(item.sourceUrl, '');
      expect(item.sourceName, '');
    });

    test('mendukung kunci camelCase', () {
      final item = ArticleItem.fromJson(
        articleJson(authorName: 'Penulis', isFeatured: true),
      );

      expect(item.authorName, 'Penulis');
      expect(item.isFeatured, isTrue);
    });
  });

  group('ArticleItem.toJson', () {
    test('hanya menulis content/source saat tersedia', () {
      final item = ArticleItem.fromJson(articleJson(title: 'A'));

      final json = item.toJson();

      expect(json['title'], 'A');
      expect(json.containsKey('content'), isFalse);
      expect(json.containsKey('sourceUrl'), isFalse);
      expect(json.containsKey('sourceName'), isFalse);
    });

    test('round-trip mempertahankan data opsional', () {
      final asli = ArticleItem.fromJson(
        articleJson(
          content: 'Isi',
          sourceUrl: 'https://x.test',
          sourceName: 'X',
        ),
      );

      final hasil = ArticleItem.fromJson(asli.toJson());

      expect(hasil.content, 'Isi');
      expect(hasil.sourceUrl, 'https://x.test');
      expect(hasil.sourceName, 'X');
      expect(hasil.title, asli.title);
    });
  });

  group('ArticleItem.copyWith', () {
    test('mengubah field terpilih saja', () {
      final asli = ArticleItem.fromJson(articleJson(title: 'A'));

      final hasil = asli.copyWith(isBookmarked: true, title: 'B');

      expect(hasil.isBookmarked, isTrue);
      expect(hasil.title, 'B');
      expect(hasil.id, asli.id);
      expect(asli.isBookmarked, isFalse);
    });
  });
}

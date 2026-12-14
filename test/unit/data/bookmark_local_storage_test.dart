import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/artikel/models/article_item.dart';
import 'package:herbscan/features/bookmark/data/bookmark_local_storage.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(initTestEnv);

  late BookmarkLocalStorage storage;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = BookmarkLocalStorage();
  });

  group('bookmark tanaman', () {
    test('mengembalikan list kosong saat belum ada data', () async {
      expect(await storage.getBookmarkedHerbs(), isEmpty);
    });

    test('menyimpan dan memuat ulang tanaman', () async {
      final items = [
        HerbItem.fromJson(herbJson(id: 'jahe')),
        HerbItem.fromJson(herbJson(id: 'kunyit')),
      ];

      await storage.saveBookmarkedHerbs(items);
      final hasil = await storage.getBookmarkedHerbs();

      expect(hasil.map((e) => e.id), ['jahe', 'kunyit']);
      expect(hasil.first.isBookmarked, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('herbscan_bookmarked_herbs'), isNotNull);
    });

    test('data rusak tidak membuat aplikasi crash', () async {
      SharedPreferences.setMockInitialValues({
        'herbscan_bookmarked_herbs': '{bukan json',
      });

      expect(await storage.getBookmarkedHerbs(), isEmpty);
    });

    test('string kosong dianggap belum ada data', () async {
      SharedPreferences.setMockInitialValues({
        'herbscan_bookmarked_herbs': '   ',
      });

      expect(await storage.getBookmarkedHerbs(), isEmpty);
    });
  });

  group('bookmark artikel', () {
    test('mengembalikan list kosong saat belum ada data', () async {
      expect(await storage.getBookmarkedArticles(), isEmpty);
    });

    test('menyimpan dan memuat ulang artikel', () async {
      final items = [
        ArticleItem.fromJson(articleJson(id: 'a1', title: 'Satu')),
        ArticleItem.fromJson(articleJson(id: 'a2', title: 'Dua')),
      ];

      await storage.saveBookmarkedArticles(items);
      final hasil = await storage.getBookmarkedArticles();

      expect(hasil.map((e) => e.id), ['a1', 'a2']);
      expect(hasil.map((e) => e.title), ['Satu', 'Dua']);
    });

    test('data rusak tidak membuat aplikasi crash', () async {
      SharedPreferences.setMockInitialValues({
        'herbscan_bookmarked_articles': jsonEncode({'bukan': 'list'}),
      });

      expect(await storage.getBookmarkedArticles(), isEmpty);
    });
  });
}

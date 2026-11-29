import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../katalog/models/herb_item.dart';
import '../../artikel/models/article_item.dart';

class BookmarkLocalStorage {
  static const String _keyHerbs = 'herbscan_bookmarked_herbs';
  static const String _keyArticles = 'herbscan_bookmarked_articles';
  static const String _keyInitialized = 'herbscan_bookmarks_initialized_v1';

  static final List<HerbItem> defaultHerbs = [
    const HerbItem(
      id: 'sirih',
      name: 'Daun Sirih',
      latinName: 'Piper betle L.',
      tags: ['Antioksidan', 'Superfood', 'Antivirus', 'Aroma Segar'],
      image: 'sirih.jpg',
      imageUrl:
          'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&auto=format&fit=crop&q=80',
      isBookmarked: true,
    ),
    const HerbItem(
      id: 'mint',
      name: 'Daun Mint',
      latinName: 'Mentha piperita L.',
      tags: ['Antioksidan', 'Superfood', 'Antivirus', 'Aroma Segar'],
      image: 'mint.jpg',
      imageUrl:
          'https://images.unsplash.com/photo-1628556270448-4d4e4148e1b1?w=400&auto=format&fit=crop&q=80',
      isBookmarked: true,
    ),
  ];

  static final List<ArticleItem> defaultArticles = [
    const ArticleItem(
      id: 'art_1',
      title: 'Waspadai Gejala Awal Serangan Jantung Sedini Mungkin',
      category: 'Tips Dokter',
      authorName: 'dr. Daana Hafidhil Islam S.Pk, M.Si.',
      timeAgo: '8 Menit Lalu',
      imageUrl:
          'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=400&auto=format&fit=crop&q=80',
      isBookmarked: true,
      content:
          'lorem ipsum dolor sit amet consectetur adipiscing elit id fugiat et voluptas quis quidem accusamus voluptas eum nihil quod occaecat esse ducimus placeat cupidatat quod quibusdam blanditiis minus veniam eos ullamco facere quo labore mollit facilis distinctio quis minus tempor blanditiis qui qui in quo omnis cumque assumenda nihil quo eligendi et atque autem dolore laborum sunt proident qui pariatur odio quis ducimus tempor dolore pariatur excepturi facilis in sint sit irure non pariatur ut iusto ea occaecat incididunt ut nulla et quidem et nam veniam id maxime non ut proident irure quis consequat velit occaecat in cumque temporibus dolor',
    ),
  ];

  Future<List<HerbItem>> getBookmarkedHerbs() async {
    final prefs = await SharedPreferences.getInstance();
    final isInit = prefs.getBool(_keyInitialized) ?? false;
    if (!isInit) {
      await saveBookmarkedHerbs(defaultHerbs);
      await saveBookmarkedArticles(defaultArticles);
      await prefs.setBool(_keyInitialized, true);
      return defaultHerbs;
    }

    final raw = prefs.getString(_keyHerbs);
    if (raw == null || raw.trim().isEmpty) return [];

    try {
      final List decoded = jsonDecode(raw) as List;
      return decoded
          .map((e) => HerbItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookmarkedHerbs(List<HerbItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_keyHerbs, jsonStr);
  }

  Future<List<ArticleItem>> getBookmarkedArticles() async {
    final prefs = await SharedPreferences.getInstance();
    final isInit = prefs.getBool(_keyInitialized) ?? false;
    if (!isInit) {
      await saveBookmarkedHerbs(defaultHerbs);
      await saveBookmarkedArticles(defaultArticles);
      await prefs.setBool(_keyInitialized, true);
      return defaultArticles;
    }

    final raw = prefs.getString(_keyArticles);
    if (raw == null || raw.trim().isEmpty) return [];

    try {
      final List decoded = jsonDecode(raw) as List;
      return decoded
          .map((e) => ArticleItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookmarkedArticles(List<ArticleItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_keyArticles, jsonStr);
  }
}

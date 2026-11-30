import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../katalog/models/herb_item.dart';
import '../../artikel/models/article_item.dart';

class BookmarkLocalStorage {
  static const String _keyHerbs = 'herbscan_bookmarked_herbs';
  static const String _keyArticles = 'herbscan_bookmarked_articles';

  /// Mengambil daftar tanaman herbal yang dibookmark
  Future<List<HerbItem>> getBookmarkedHerbs() async {
    final prefs = await SharedPreferences.getInstance();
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

  /// Menyimpan daftar tanaman herbal yang dibookmark
  Future<void> saveBookmarkedHerbs(List<HerbItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_keyHerbs, jsonStr);
  }

  /// Mengambil daftar artikel yang dibookmark
  Future<List<ArticleItem>> getBookmarkedArticles() async {
    final prefs = await SharedPreferences.getInstance();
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

  /// Menyimpan daftar artikel yang dibookmark
  Future<void> saveBookmarkedArticles(List<ArticleItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_keyArticles, jsonStr);
  }
}

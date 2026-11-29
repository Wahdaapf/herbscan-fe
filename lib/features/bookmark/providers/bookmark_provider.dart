import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../katalog/models/herb_item.dart';
import '../../artikel/models/article_item.dart';
import '../data/bookmark_local_storage.dart';

class BookmarkState {
  final List<HerbItem> bookmarkedHerbs;
  final List<ArticleItem> bookmarkedArticles;
  final bool isLoading;

  const BookmarkState({
    this.bookmarkedHerbs = const [],
    this.bookmarkedArticles = const [],
    this.isLoading = false,
  });

  bool isHerbBookmarked(String idOrName) {
    final target = idOrName.toLowerCase().trim();
    if (target.isEmpty) return false;
    return bookmarkedHerbs.any((h) =>
        h.id.toLowerCase().trim() == target ||
        h.classId.toLowerCase().trim() == target ||
        h.name.toLowerCase().trim() == target);
  }

  bool isArticleBookmarked(String idOrTitle) {
    final target = idOrTitle.toLowerCase().trim();
    if (target.isEmpty) return false;
    return bookmarkedArticles.any((a) =>
        a.id.toLowerCase().trim() == target ||
        a.title.toLowerCase().trim() == target);
  }

  BookmarkState copyWith({
    List<HerbItem>? bookmarkedHerbs,
    List<ArticleItem>? bookmarkedArticles,
    bool? isLoading,
  }) {
    return BookmarkState(
      bookmarkedHerbs: bookmarkedHerbs ?? this.bookmarkedHerbs,
      bookmarkedArticles: bookmarkedArticles ?? this.bookmarkedArticles,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class BookmarkNotifier extends Notifier<BookmarkState> {
  final BookmarkLocalStorage _storage = BookmarkLocalStorage();

  @override
  BookmarkState build() {
    Future.microtask(() => loadBookmarks());
    return const BookmarkState(isLoading: true);
  }

  Future<void> loadBookmarks() async {
    final herbs = await _storage.getBookmarkedHerbs();
    final articles = await _storage.getBookmarkedArticles();
    state = state.copyWith(
      bookmarkedHerbs: herbs,
      bookmarkedArticles: articles,
      isLoading: false,
    );
  }

  Future<void> toggleHerbBookmark(HerbItem herb) async {
    final isAlready = state.isHerbBookmarked(herb.id.isNotEmpty ? herb.id : herb.name);
    final updated = List<HerbItem>.from(state.bookmarkedHerbs);

    if (isAlready) {
      final targetId = herb.id.toLowerCase().trim();
      final targetName = herb.name.toLowerCase().trim();
      updated.removeWhere((h) =>
          (targetId.isNotEmpty && h.id.toLowerCase().trim() == targetId) ||
          h.name.toLowerCase().trim() == targetName);
    } else {
      updated.add(herb.copyWith(isBookmarked: true));
    }

    state = state.copyWith(bookmarkedHerbs: updated);
    await _storage.saveBookmarkedHerbs(updated);
  }

  Future<void> toggleArticleBookmark(ArticleItem article) async {
    final isAlready = state.isArticleBookmarked(
        article.id.isNotEmpty ? article.id : article.title);
    final updated = List<ArticleItem>.from(state.bookmarkedArticles);

    if (isAlready) {
      final targetId = article.id.toLowerCase().trim();
      final targetTitle = article.title.toLowerCase().trim();
      updated.removeWhere((a) =>
          (targetId.isNotEmpty && a.id.toLowerCase().trim() == targetId) ||
          a.title.toLowerCase().trim() == targetTitle);
    } else {
      updated.add(article.copyWith(isBookmarked: true));
    }

    state = state.copyWith(bookmarkedArticles: updated);
    await _storage.saveBookmarkedArticles(updated);
  }

  Future<void> removeHerbBookmark(String idOrName) async {
    final target = idOrName.toLowerCase().trim();
    final updated = List<HerbItem>.from(state.bookmarkedHerbs);
    updated.removeWhere((h) =>
        h.id.toLowerCase().trim() == target ||
        h.classId.toLowerCase().trim() == target ||
        h.name.toLowerCase().trim() == target);
    state = state.copyWith(bookmarkedHerbs: updated);
    await _storage.saveBookmarkedHerbs(updated);
  }

  Future<void> removeArticleBookmark(String idOrTitle) async {
    final target = idOrTitle.toLowerCase().trim();
    final updated = List<ArticleItem>.from(state.bookmarkedArticles);
    updated.removeWhere((a) =>
        a.id.toLowerCase().trim() == target ||
        a.title.toLowerCase().trim() == target);
    state = state.copyWith(bookmarkedArticles: updated);
    await _storage.saveBookmarkedArticles(updated);
  }
}

final bookmarkProvider =
    NotifierProvider<BookmarkNotifier, BookmarkState>(BookmarkNotifier.new);

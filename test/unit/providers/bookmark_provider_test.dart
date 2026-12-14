import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/artikel/models/article_item.dart';
import 'package:herbscan/features/bookmark/providers/bookmark_provider.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(initTestEnv);

  late HerbItem jahe;
  late HerbItem kunyit;
  late ArticleItem artikel;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    jahe = HerbItem.fromJson(herbJson(id: 'jahe', name: 'Jahe'));
    kunyit = HerbItem.fromJson(herbJson(id: 'kunyit', name: 'Kunyit'));
    artikel = ArticleItem.fromJson(
      articleJson(id: 'a1', title: 'Manfaat Jahe'),
    );
  });

  /// Membuat container baru lalu memuat bookmark dari storage.
  /// Dipakai untuk memastikan data benar-benar tersimpan permanen.
  Future<(ProviderContainer, BookmarkState)> reload() async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(bookmarkProvider.notifier).loadBookmarks();
    return (container, container.read(bookmarkProvider));
  }

  Future<BookmarkNotifier> freshNotifier() async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(bookmarkProvider.notifier);
    // Biarkan microtask loadBookmarks bawaan build() selesai dulu.
    await Future<void>.delayed(Duration.zero);
    await notifier.loadBookmarks();
    return notifier;
  }

  group('BookmarkState', () {
    test('isHerbBookmarked mencocokkan id maupun nama (case-insensitive)', () {
      final state = BookmarkState(bookmarkedHerbs: [jahe]);

      expect(state.isHerbBookmarked('jahe'), isTrue);
      expect(state.isHerbBookmarked('JAHE'), isTrue);
      expect(state.isHerbBookmarked(' jahe '), isTrue);
      expect(state.isHerbBookmarked('kunyit'), isFalse);
      expect(state.isHerbBookmarked(''), isFalse);
    });

    test('isArticleBookmarked mencocokkan id maupun judul', () {
      final state = BookmarkState(bookmarkedArticles: [artikel]);

      expect(state.isArticleBookmarked('a1'), isTrue);
      expect(state.isArticleBookmarked('manfaat jahe'), isTrue);
      expect(state.isArticleBookmarked('lain'), isFalse);
      expect(state.isArticleBookmarked('  '), isFalse);
    });
  });

  group('BookmarkNotifier tanaman', () {
    test('menambah lalu menghapus bookmark dan menyimpannya', () async {
      final notifier = await freshNotifier();

      await notifier.toggleHerbBookmark(jahe);

      var (_, state) = await reload();
      expect(state.bookmarkedHerbs.map((e) => e.id), ['jahe']);
      expect(state.bookmarkedHerbs.single.isBookmarked, isTrue);

      await notifier.toggleHerbBookmark(jahe);

      (_, state) = await reload();
      expect(state.bookmarkedHerbs, isEmpty);
    });

    test('toggle memakai nama bila id kosong', () async {
      final tanpaId = HerbItem.fromJson(herbJson(id: '', name: 'Sirih'));
      final notifier = await freshNotifier();

      await notifier.toggleHerbBookmark(tanpaId);
      await notifier.toggleHerbBookmark(tanpaId);

      final (_, state) = await reload();
      expect(state.bookmarkedHerbs, isEmpty);
    });

    test('removeHerbBookmark menerima id, classId, atau nama', () async {
      final notifier = await freshNotifier();
      await notifier.toggleHerbBookmark(jahe);
      await notifier.toggleHerbBookmark(kunyit);

      await notifier.removeHerbBookmark('JAHE');

      final (container, state) = await reload();
      expect(state.bookmarkedHerbs.map((e) => e.id), ['kunyit']);
      expect(
        container.read(bookmarkProvider).isHerbBookmarked('jahe'),
        isFalse,
      );
    });

    test('data tersimpan dapat dimuat pada container baru', () async {
      final notifier = await freshNotifier();
      await notifier.toggleHerbBookmark(jahe);

      final (container, state) = await reload();

      expect(state.bookmarkedHerbs.map((e) => e.id), ['jahe']);
      expect(container.read(bookmarkProvider).isHerbBookmarked('Jahe'), isTrue);
    });
  });

  group('BookmarkNotifier artikel', () {
    test('menambah lalu menghapus bookmark artikel', () async {
      final notifier = await freshNotifier();

      await notifier.toggleArticleBookmark(artikel);

      var (_, state) = await reload();
      expect(state.bookmarkedArticles.map((e) => e.id), ['a1']);
      expect(state.bookmarkedArticles.single.isBookmarked, isTrue);

      await notifier.toggleArticleBookmark(artikel);

      (_, state) = await reload();
      expect(state.bookmarkedArticles, isEmpty);
    });

    test('removeArticleBookmark menerima id atau judul', () async {
      final notifier = await freshNotifier();
      await notifier.toggleArticleBookmark(artikel);

      await notifier.removeArticleBookmark('manfaat jahe');

      final (_, state) = await reload();
      expect(state.bookmarkedArticles, isEmpty);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/artikel/data/article_repository.dart';

import '../helpers/test_helpers.dart';

void main() {
  late FakeHttpClientAdapter adapter;
  late ArticleRepository repository;

  setUp(() {
    adapter = FakeHttpClientAdapter();
    repository = ArticleRepository(buildDio(adapter));
  });

  group('getArticles', () {
    test('mengirim limit, offset, search, category, dan featured', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [articleJson(id: 'a1', title: 'Judul')],
      });

      final items = await repository.getArticles(
        search: '  jahe ',
        category: ' Imunitas ',
        featured: true,
        limit: 10,
        offset: 20,
      );

      expect(adapter.lastRequest.method, 'GET');
      expect(adapter.lastRequest.path, '/api/articles');
      expect(adapter.lastRequest.queryParameters, {
        'limit': 10,
        'offset': 20,
        'search': 'jahe',
        'category': 'Imunitas',
        'featured': true,
      });
      expect(items.single.id, 'a1');
    });

    test('tidak mengirim filter opsional bila kosong', () async {
      adapter.handler = (options, body) => jsonResponse({'data': <dynamic>[]});

      await repository.getArticles();

      expect(adapter.lastRequest.queryParameters, {'limit': 50, 'offset': 0});
    });

    test('mengabaikan entri data yang bukan objek', () async {
      adapter.handler = (options, body) => jsonResponse({
        'data': [articleJson(id: 'a1'), 'bukan-objek', 42],
      });

      final items = await repository.getArticles();

      expect(items.map((e) => e.id), ['a1']);
    });

    test('mengembalikan list kosong bila data bukan list', () async {
      adapter.handler = (options, body) => jsonResponse({'data': 'rusak'});

      final items = await repository.getArticles();

      expect(items, isEmpty);
    });

    test('meneruskan pesan detail dari backend', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Artikel gagal dimuat'}, statusCode: 500);

      await expectLater(
        repository.getArticles(),
        throwsA(
          predicate(
            (e) =>
                e is Exception && e.toString().contains('Artikel gagal dimuat'),
          ),
        ),
      );
    });
  });

  group('getArticle', () {
    test('memparsing detail artikel', () async {
      adapter.handler = (options, body) =>
          jsonResponse(articleJson(id: 'a1', title: 'Detail'));

      final item = await repository.getArticle('a1');

      expect(adapter.lastRequest.path, '/api/articles/a1');
      expect(item?.title, 'Detail');
    });

    test('mengembalikan null untuk artikel yang tidak ada (404)', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Not found'}, statusCode: 404);

      final item = await repository.getArticle('hilang');

      expect(item, isNull);
    });

    test('meneruskan pesan detail untuk error selain 404', () async {
      adapter.handler = (options, body) =>
          jsonResponse({'detail': 'Server error'}, statusCode: 500);

      await expectLater(
        repository.getArticle('a1'),
        throwsA(
          predicate(
            (e) => e is Exception && e.toString().contains('Server error'),
          ),
        ),
      );
    });
  });
}

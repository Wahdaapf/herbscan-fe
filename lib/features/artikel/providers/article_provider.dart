import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/article_repository.dart';
import '../models/article_item.dart';

/// Daftar artikel dari backend untuk halaman beranda dan daftar artikel.
final articlesProvider = FutureProvider<List<ArticleItem>>((ref) async {
  final repo = ref.watch(articleRepositoryProvider);
  return repo.getArticles(limit: 50);
});

/// Detail artikel berdasarkan ID, dipakai saat halaman dibuka lewat deep link
/// atau ketika data `extra` tidak tersedia.
final articleDetailProvider =
    FutureProvider.family<ArticleItem?, String>((ref, id) async {
  final repo = ref.watch(articleRepositoryProvider);
  return repo.getArticle(id);
});

class ArticleItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String authorName;
  final String authorInitials;
  final String imageUrl;
  final String timeAgo;
  final bool isBookmarked;
  final bool isFeatured;
  final String? content;

  const ArticleItem({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.authorName,
    this.authorInitials = 'DH',
    required this.imageUrl,
    this.timeAgo = '8 Menit Lalu',
    this.isBookmarked = false,
    this.isFeatured = false,
    this.content,
  });

  ArticleItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? authorName,
    String? authorInitials,
    String? imageUrl,
    String? timeAgo,
    bool? isBookmarked,
    bool? isFeatured,
    String? content,
  }) {
    return ArticleItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      authorName: authorName ?? this.authorName,
      authorInitials: authorInitials ?? this.authorInitials,
      imageUrl: imageUrl ?? this.imageUrl,
      timeAgo: timeAgo ?? this.timeAgo,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isFeatured: isFeatured ?? this.isFeatured,
      content: content ?? this.content,
    );
  }
}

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
  final String sourceUrl;
  final String sourceName;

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
    this.sourceUrl = '',
    this.sourceName = '',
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
    String? sourceUrl,
    String? sourceName,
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
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceName: sourceName ?? this.sourceName,
    );
  }

  factory ArticleItem.fromJson(Map<String, dynamic> json) {
    return ArticleItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      authorName:
          json['authorName']?.toString() ??
          json['author_name']?.toString() ??
          '',
      authorInitials:
          json['authorInitials']?.toString() ??
          json['author_initials']?.toString() ??
          'DH',
      imageUrl:
          json['imageUrl']?.toString() ?? json['image_url']?.toString() ?? '',
      timeAgo:
          json['timeAgo']?.toString() ??
          json['time_ago']?.toString() ??
          '8 Menit Lalu',
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      isFeatured:
          json['isFeatured'] as bool? ?? json['is_featured'] as bool? ?? false,
      content: json['content']?.toString(),
      sourceUrl:
          json['sourceUrl']?.toString() ?? json['source_url']?.toString() ?? '',
      sourceName:
          json['sourceName']?.toString() ??
          json['source_name']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'authorName': authorName,
      'authorInitials': authorInitials,
      'imageUrl': imageUrl,
      'timeAgo': timeAgo,
      'isBookmarked': isBookmarked,
      'isFeatured': isFeatured,
      if (content != null) 'content': content,
      if (sourceUrl.isNotEmpty) 'sourceUrl': sourceUrl,
      if (sourceName.isNotEmpty) 'sourceName': sourceName,
    };
  }
}

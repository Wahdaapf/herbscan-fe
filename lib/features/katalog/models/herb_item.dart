class HerbItem {
  final String id;
  final String name;
  final String latinName;
  final List<String> tags;
  final String imageUrl;
  final List<String> categories;
  final bool isBookmarked;

  const HerbItem({
    required this.id,
    required this.name,
    required this.latinName,
    required this.tags,
    required this.imageUrl,
    required this.categories,
    this.isBookmarked = false,
  });

  HerbItem copyWith({
    String? id,
    String? name,
    String? latinName,
    List<String>? tags,
    String? imageUrl,
    List<String>? categories,
    bool? isBookmarked,
  }) {
    return HerbItem(
      id: id ?? this.id,
      name: name ?? this.name,
      latinName: latinName ?? this.latinName,
      tags: tags ?? this.tags,
      imageUrl: imageUrl ?? this.imageUrl,
      categories: categories ?? this.categories,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

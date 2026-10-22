class HerbItem {
  final String id;
  final String name;
  final String latinName;
  final String? family;
  final String? description;
  final List<String> benefits;
  final String? usage;
  final bool isHerbal;
  final List<String> tags;
  final String imageUrl;
  final List<String> categories;
  final bool isBookmarked;

  const HerbItem({
    required this.id,
    required this.name,
    required this.latinName,
    this.family,
    this.description,
    this.benefits = const [],
    this.usage,
    this.isHerbal = true,
    required this.tags,
    required this.imageUrl,
    required this.categories,
    this.isBookmarked = false,
  });

  String get classId => id;

  /// Mapping foto herbal berkualitas tinggi berdasarkan class_id
  static const Map<String, String> defaultImages = {
    'belimbing_wuluh':
        'https://images.unsplash.com/photo-1546842931-886c185b4c8c?w=400&auto=format&fit=crop&q=80',
    'jambu_biji':
        'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80',
    'jeruk_nipis':
        'https://images.unsplash.com/photo-1590502593747-42a996133562?w=400&auto=format&fit=crop&q=80',
    'kemangi':
        'https://images.unsplash.com/photo-1608686207856-001b95cf60ca?w=400&auto=format&fit=crop&q=80',
    'lidah_buaya':
        'https://images.unsplash.com/photo-1596547609652-9cf5d8d76921?w=400&auto=format&fit=crop&q=80',
    'nangka':
        'https://images.unsplash.com/photo-1528183429752-a97d0bf99b5a?w=400&auto=format&fit=crop&q=80',
    'pandan':
        'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=400&auto=format&fit=crop&q=80',
    'pepaya':
        'https://images.unsplash.com/photo-1545241047-6083a3684587?w=400&auto=format&fit=crop&q=80',
    'seledri':
        'https://images.unsplash.com/photo-1615485500704-8e990f9900f7?w=400&auto=format&fit=crop&q=80',
    'sirih':
        'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80',
  };

  /// Factory untuk mem-parsing data JSON dari API /api/plants
  factory HerbItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['class_id'] ?? json['id'] ?? '';
    final rawName = json['name'] ?? '';
    final rawLatinName = json['latin_name'] ?? json['latinName'] ?? '';
    final rawFamily = json['family'] as String?;
    final rawDescription = json['description'] as String?;
    final rawUsage = json['usage'] as String?;
    final isHerbal = json['is_herbal'] as bool? ?? true;

    // Parsing benefits
    final List<String> benefits = [];
    if (json['benefits'] is List) {
      for (final b in json['benefits']) {
        if (b != null) benefits.add(b.toString());
      }
    }

    // Tentukan tags (dari benefits pertama atau default)
    List<String> tags = [];
    if (json['tags'] is List) {
      tags = (json['tags'] as List).map((e) => e.toString()).toList();
    } else if (benefits.isNotEmpty) {
      tags = benefits.take(3).map((b) {
        // Ambil frasa singkat jika terlalu panjang
        if (b.length > 20) {
          final words = b.split(' ');
          return words.take(2).join(' ');
        }
        return b;
      }).toList();
    } else {
      tags = ['Herbal Alami', 'Antioksidan'];
    }

    // Tentukan kategori otomatis berdasarkan khasiat/deskripsi
    final fullText = '$rawName ${rawDescription ?? ''} ${benefits.join(' ')}'.toLowerCase();
    final Set<String> categories = {'Semua'};

    if (fullText.contains('imun') ||
        fullText.contains('antioksidan') ||
        fullText.contains('tahan tubuh') ||
        fullText.contains('trombosit')) {
      categories.add('Imunitas');
    }
    if (fullText.contains('diabetes') ||
        fullText.contains('gula darah') ||
        fullText.contains('glukosa')) {
      categories.add('Diabetes');
    }
    if (fullText.contains('kolesterol') ||
        fullText.contains('jantung') ||
        fullText.contains('asam urat')) {
      categories.add('Kolesterol');
    }
    if (fullText.contains('darah tinggi') ||
        fullText.contains('hipertensi') ||
        fullText.contains('tekanan darah')) {
      categories.add('Darah Tinggi');
    }
    if (fullText.contains('cerna') ||
        fullText.contains('diare') ||
        fullText.contains('lambung') ||
        fullText.contains('maag') ||
        fullText.contains('usus')) {
      categories.add('Pencernaan');
    }
    if (fullText.contains('flu') ||
        fullText.contains('batuk') ||
        fullText.contains('hidung') ||
        fullText.contains('pernapasan') ||
        fullText.contains('demam')) {
      categories.add('Batuk & Flu');
    }

    // Gambar: dari API jika ada, atau mapping class_id, atau default
    final imageUrl = json['image_url'] ??
        json['imageUrl'] ??
        defaultImages[rawId] ??
        'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80';

    return HerbItem(
      id: rawId.toString(),
      name: rawName.toString(),
      latinName: rawLatinName.toString(),
      family: rawFamily,
      description: rawDescription,
      benefits: benefits,
      usage: rawUsage,
      isHerbal: isHerbal,
      tags: tags,
      imageUrl: imageUrl.toString(),
      categories: categories.toList(),
      isBookmarked: json['isBookmarked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'class_id': id,
      'name': name,
      'latin_name': latinName,
      'family': family,
      'description': description,
      'benefits': benefits,
      'usage': usage,
      'is_herbal': isHerbal,
      'tags': tags,
      'imageUrl': imageUrl,
      'categories': categories,
      'isBookmarked': isBookmarked,
    };
  }

  HerbItem copyWith({
    String? id,
    String? name,
    String? latinName,
    String? family,
    String? description,
    List<String>? benefits,
    String? usage,
    bool? isHerbal,
    List<String>? tags,
    String? imageUrl,
    List<String>? categories,
    bool? isBookmarked,
  }) {
    return HerbItem(
      id: id ?? this.id,
      name: name ?? this.name,
      latinName: latinName ?? this.latinName,
      family: family ?? this.family,
      description: description ?? this.description,
      benefits: benefits ?? this.benefits,
      usage: usage ?? this.usage,
      isHerbal: isHerbal ?? this.isHerbal,
      tags: tags ?? this.tags,
      imageUrl: imageUrl ?? this.imageUrl,
      categories: categories ?? this.categories,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

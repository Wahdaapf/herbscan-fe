import '../../../core/constants/app_env.dart';

/// Model untuk detail setiap manfaat/khasiat dalam array "benefit"
class HerbBenefitItem {
  final String icon;
  final String name;
  final String description;

  const HerbBenefitItem({
    required this.icon,
    required this.name,
    required this.description,
  });

  factory HerbBenefitItem.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return HerbBenefitItem(
        icon: json['icon']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
      );
    } else if (json is Map) {
      return HerbBenefitItem(
        icon: json['icon']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
      );
    } else {
      // Fallback jika format lama berupa string
      return HerbBenefitItem(
        icon: 'sparkles',
        name: json?.toString() ?? '',
        description: '',
      );
    }
  }

  Map<String, dynamic> toJson() => {
    'icon': icon,
    'name': name,
    'description': description,
  };
}

/// Model untuk langkah-langkah pengolahan dalam "recommendation.step"
class HerbStepItem {
  final int stepNumber;
  final String name;
  final String description;

  const HerbStepItem({
    required this.stepNumber,
    required this.name,
    required this.description,
  });

  factory HerbStepItem.fromJson(Map<String, dynamic> json) {
    return HerbStepItem(
      stepNumber: json['step_number'] is int
          ? json['step_number'] as int
          : int.tryParse(json['step_number']?.toString() ?? '1') ?? 1,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'step_number': stepNumber,
    'name': name,
    'description': description,
  };
}

/// Model untuk rekomendasi pengolahan/resep dalam objek "recommendation"
class HerbRecommendationItem {
  final String name;
  final String description;
  final String warning;
  final List<HerbStepItem> steps;

  const HerbRecommendationItem({
    required this.name,
    required this.description,
    required this.warning,
    required this.steps,
  });

  factory HerbRecommendationItem.fromJson(Map<String, dynamic> json) {
    final List<HerbStepItem> stepList = [];
    if (json['step'] is List) {
      for (final s in json['step']) {
        if (s is Map<String, dynamic>) {
          stepList.add(HerbStepItem.fromJson(s));
        } else if (s is Map) {
          stepList.add(HerbStepItem.fromJson(Map<String, dynamic>.from(s)));
        }
      }
    }

    return HerbRecommendationItem(
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      warning: json['warning']?.toString() ?? '',
      steps: stepList,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'warning': warning,
    'step': steps.map((e) => e.toJson()).toList(),
  };
}

/// Model Utama Tanaman Herbal (Menyesuaikan Skema Lengkap Firebase & API)
class HerbItem {
  final String id;
  final String name;
  final String latinName;
  final String? kategoriId;
  final String? family;
  final String? description;
  final List<String> tags;
  final List<HerbBenefitItem> benefits;
  final HerbRecommendationItem? recommendation;
  final String? youtube;
  final String image;
  final String imageUrl;
  final List<String> categories;
  final bool isBookmarked;
  final bool isHerbal;

  /// Jumlah pemindaian tanaman ini (diisi backend pada endpoint
  /// `GET /api/plants/popular`). Bernilai 0 untuk data katalog biasa.
  final int scanCount;

  const HerbItem({
    required this.id,
    required this.name,
    required this.latinName,
    this.kategoriId,
    this.family,
    this.description,
    this.tags = const [],
    this.benefits = const [],
    this.recommendation,
    this.youtube,
    required this.image,
    required this.imageUrl,
    this.categories = const ['Semua'],
    this.isBookmarked = false,
    this.isHerbal = true,
    this.scanCount = 0,
  });

  String get classId => id;

  /// URL gambar katalog yang selalu diturunkan dari class_id.
  /// Dipakai saat render ulang data tersimpan (mis. bookmark) agar gambarnya
  /// sama dengan katalog dan tidak memakai URL lama yang mungkin usang.
  String get catalogImageUrl {
    final slug = id.trim();
    if (slug.isEmpty) {
      if (image.startsWith('http://') || image.startsWith('https://')) {
        return image;
      }
      final fallback = image.replaceFirst(RegExp(r'\.[^.]+$'), '');
      return AppEnv.plantImageUrl('$fallback.jpeg');
    }
    return AppEnv.plantImageUrl('$slug.jpeg');
  }

  /// Helper untuk mengambil nama khasiat dalam bentuk list string sederhana
  List<String> get benefitNames => benefits.map((b) => b.name).toList();

  /// Factory untuk mem-parsing data JSON dari Firebase / API
  factory HerbItem.fromJson(Map<String, dynamic> json) {
    final rawId = (json['class_id'] ?? json['id'] ?? '').toString();
    final rawName = json['name']?.toString() ?? '';
    final rawLatinName =
        (json['latin_name'] ?? json['latinName'])?.toString() ?? '';
    final rawKategoriId = json['kategori_id']?.toString();
    final rawFamily = json['family']?.toString();
    final rawDescription = json['description']?.toString();
    final rawYoutube = json['youtube']?.toString();

    // 1. Parsing Tag (Array String)
    final List<String> tagList = [];
    final rawTags = json['tag'] ?? json['tags'];
    if (rawTags is List) {
      for (final t in rawTags) {
        if (t != null && t.toString().trim().isNotEmpty) {
          tagList.add(t.toString().trim());
        }
      }
    }

    // 2. Parsing Benefit (Array Objek icon, name, description)
    final List<HerbBenefitItem> benefitList = [];
    final rawBenefits = json['benefit'] ?? json['benefits'];
    if (rawBenefits is List) {
      for (final b in rawBenefits) {
        if (b != null) {
          benefitList.add(HerbBenefitItem.fromJson(b));
        }
      }
    }

    // 3. Parsing Recommendation (Objek name, description, warning, step)
    HerbRecommendationItem? recItem;
    if (json['recommendation'] is Map<String, dynamic>) {
      recItem = HerbRecommendationItem.fromJson(
        json['recommendation'] as Map<String, dynamic>,
      );
    } else if (json['recommendation'] is Map) {
      recItem = HerbRecommendationItem.fromJson(
        Map<String, dynamic>.from(json['recommendation'] as Map),
      );
    }

    // 4. Parsing Image & ImageUrl khusus katalog & detail (/static/plants/{filename})
    // Backend sudah mengirim `image`/`image_url` sesuai class_id. Jika URL eksplisit
    // tidak ada, URL diturunkan dari class_id sebagai fallback; variasi ekstensi
    // ditangani FallbackNetworkImage.
    final rawImage =
        (json['image'] ?? json['image_url'] ?? json['imageUrl'])
            ?.toString()
            .trim() ??
        '';
    final rawImageUrl =
        (json['image_url'] ?? json['imageUrl'])?.toString().trim() ?? '';
    final explicitUrl = rawImageUrl.startsWith('http')
        ? rawImageUrl
        : (rawImage.startsWith('http') ? rawImage : '');
    final slug = rawId.isNotEmpty
        ? rawId
        : rawImage.replaceFirst(RegExp(r'\.[^.]+$'), '');
    final imageUrl = explicitUrl.isNotEmpty
        ? explicitUrl
        : AppEnv.plantImageUrl('$slug.jpeg');

    // 5. Status Herbal
    final isHerbal =
        (json['is_herbal'] as bool?) ??
        (rawKategoriId != 'bukan_herbal' && rawId != 'bukan_herbal');

    // 6. Penentuan Kategori Filter UI (Semua, Imunitas, Diabetes, Kolesterol, Darah Tinggi, Pencernaan, Batuk & Flu)
    final fullText = [
      rawName,
      rawLatinName,
      tagList.join(' '),
      benefitList.map((b) => '${b.name} ${b.description}').join(' '),
      rawDescription ?? '',
    ].join(' ').toLowerCase();

    final Set<String> categories = {'Semua'};

    if (fullText.contains('imun') ||
        fullText.contains('antioksidan') ||
        fullText.contains('tahan tubuh') ||
        fullText.contains('trombosit') ||
        fullText.contains('dbd')) {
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
        fullText.contains('tekanan darah') ||
        fullText.contains('tensi')) {
      categories.add('Darah Tinggi');
    }
    if (fullText.contains('cerna') ||
        fullText.contains('diare') ||
        fullText.contains('lambung') ||
        fullText.contains('maag') ||
        fullText.contains('usus') ||
        fullText.contains('nafsu makan')) {
      categories.add('Pencernaan');
    }
    if (fullText.contains('flu') ||
        fullText.contains('batuk') ||
        fullText.contains('hidung') ||
        fullText.contains('pernapasan') ||
        fullText.contains('demam') ||
        fullText.contains('radang') ||
        fullText.contains('antiseptik')) {
      categories.add('Batuk & Flu');
    }

    return HerbItem(
      id: rawId,
      name: rawName,
      latinName: rawLatinName,
      kategoriId: rawKategoriId,
      family: rawFamily,
      description: rawDescription,
      tags: tagList,
      benefits: benefitList,
      recommendation: recItem,
      youtube: rawYoutube,
      image: rawImage.isNotEmpty ? rawImage : '$slug.jpeg',
      imageUrl: imageUrl,
      categories: categories.toList(),
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      isHerbal: isHerbal,
      scanCount: (json['scan_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'class_id': id,
      'name': name,
      'latin_name': latinName,
      'kategori_id': kategoriId,
      'family': family,
      'description': description,
      'tag': tags,
      'benefit': benefits.map((b) => b.toJson()).toList(),
      'recommendation': recommendation?.toJson(),
      'youtube': youtube,
      'image': image,
      'imageUrl': imageUrl,
      'categories': categories,
      'isBookmarked': isBookmarked,
      'is_herbal': isHerbal,
      'scan_count': scanCount,
    };
  }

  HerbItem copyWith({
    String? id,
    String? name,
    String? latinName,
    String? kategoriId,
    String? family,
    String? description,
    List<String>? tags,
    List<HerbBenefitItem>? benefits,
    HerbRecommendationItem? recommendation,
    String? youtube,
    String? image,
    String? imageUrl,
    List<String>? categories,
    bool? isBookmarked,
    bool? isHerbal,
    int? scanCount,
  }) {
    return HerbItem(
      id: id ?? this.id,
      name: name ?? this.name,
      latinName: latinName ?? this.latinName,
      kategoriId: kategoriId ?? this.kategoriId,
      family: family ?? this.family,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      benefits: benefits ?? this.benefits,
      recommendation: recommendation ?? this.recommendation,
      youtube: youtube ?? this.youtube,
      image: image ?? this.image,
      imageUrl: imageUrl ?? this.imageUrl,
      categories: categories ?? this.categories,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isHerbal: isHerbal ?? this.isHerbal,
      scanCount: scanCount ?? this.scanCount,
    );
  }
}

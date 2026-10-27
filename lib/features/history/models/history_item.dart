/// Model untuk item riwayat pemindaian daun herbal
class HistoryItem {
  final String id;
  final String plantName;
  final String latinName;
  final String accuracy;
  final String date;
  final DateTime timestamp;
  final String? imagePath;
  final String? imageUrl;
  final List<String> benefits;
  final String? description;

  const HistoryItem({
    required this.id,
    required this.plantName,
    required this.latinName,
    required this.accuracy,
    required this.date,
    required this.timestamp,
    this.imagePath,
    this.imageUrl,
    this.benefits = const [],
    this.description,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id']?.toString() ?? '',
      plantName: json['plantName']?.toString() ?? '',
      latinName: json['latinName']?.toString() ?? '',
      accuracy: json['accuracy']?.toString() ?? '90%',
      date: json['date']?.toString() ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      imagePath: json['imagePath']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      benefits: json['benefits'] is List
          ? (json['benefits'] as List).map((e) => e.toString()).toList()
          : const [],
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantName': plantName,
      'latinName': latinName,
      'accuracy': accuracy,
      'date': date,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'benefits': benefits,
      'description': description,
    };
  }

  HistoryItem copyWith({
    String? id,
    String? plantName,
    String? latinName,
    String? accuracy,
    String? date,
    DateTime? timestamp,
    String? imagePath,
    String? imageUrl,
    List<String>? benefits,
    String? description,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      plantName: plantName ?? this.plantName,
      latinName: latinName ?? this.latinName,
      accuracy: accuracy ?? this.accuracy,
      date: date ?? this.date,
      timestamp: timestamp ?? this.timestamp,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      benefits: benefits ?? this.benefits,
      description: description ?? this.description,
    );
  }
}

/// Data riwayat default awal (sesuai visual mockup Gambar 1 & Gambar 2)
final List<HistoryItem> initialMockHistory = [
  HistoryItem(
    id: 'hist_1',
    plantName: 'Daun Kemangi',
    latinName: 'Ocimum basilicum L.',
    accuracy: '90%',
    date: '14 / 10 / 2026',
    timestamp: DateTime(2026, 10, 14, 12, 21),
    imageUrl:
        'https://images.unsplash.com/photo-1608686207856-001b95cf60ca?w=400&auto=format&fit=crop&q=80',
    benefits: const [
      'Antioksidan Alami',
      'Meningkatkan Imunitas Tubuh',
      'Meredakan Stres & Kecemasan',
      'Menjaga Kesehatan Jantung',
    ],
    description:
        'Daun kemangi kaya akan antioksidan, beta-karoten, dan lutein yang sangat baik untuk menjaga daya tahan tubuh dan menyehatkan fungsi kardiovaskular.',
  ),
  HistoryItem(
    id: 'hist_2',
    plantName: 'Daun Kumis Kucing',
    latinName: 'Orthosiphon aristatus',
    accuracy: '96%',
    date: '10 / 10 / 2026',
    timestamp: DateTime(2026, 10, 10, 10, 15),
    imageUrl:
        'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=400&auto=format&fit=crop&q=80',
    benefits: const [
      'Infeksi Saluran Kemih',
      'Menurunkan Tekanan Darah',
      'Meredakan Asam Urat & Rematik',
      'Antiinflamasi Alami',
    ],
    description:
        'Tanaman herbal kumis kucing dipercaya sejak turun temurun sebagai diuretik alami yang membantu meluruhkan batu ginjal dan menjaga kesehatan saluran kemih.',
  ),
  HistoryItem(
    id: 'hist_3',
    plantName: 'Daun Jeruk',
    latinName: 'Citrus hystrix',
    accuracy: '87%',
    date: '10 / 10 / 2026',
    timestamp: DateTime(2026, 10, 10, 9, 30),
    imageUrl:
        'https://images.unsplash.com/photo-1590005354167-6da97870c757?w=400&auto=format&fit=crop&q=80',
    benefits: const [
      'Antibakteri Alami',
      'Kesehatan Gigi & Mulut',
      'Meredakan Radang',
      'Aromaterapi Relaksasi',
    ],
    description:
        'Daun jeruk purut mengandung minyak atsiri sitronelal dan senyawa bioaktif dengan sifat antiseptik dan antibakteri kuat.',
  ),
];

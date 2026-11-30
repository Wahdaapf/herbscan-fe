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

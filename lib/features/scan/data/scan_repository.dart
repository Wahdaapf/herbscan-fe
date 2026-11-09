import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../katalog/models/herb_item.dart';

/// Model hasil pemindaian dan klasifikasi dari endpoint POST /api/classify
class ScanClassificationResult {
  final String classId;
  final String plantName;
  final String latinName;
  final String? family;
  final String? description;
  final List<String> tags;
  final List<HerbBenefitItem> benefits;
  final HerbRecommendationItem? recommendation;
  final String? youtube;
  final String? imageUrl;
  final double confidence;
  final int confidencePercent;
  final String confidenceLevel;
  final bool isHerbal;
  final String? scanId;
  final HerbItem herbItem;

  const ScanClassificationResult({
    required this.classId,
    required this.plantName,
    required this.latinName,
    this.family,
    this.description,
    this.tags = const [],
    this.benefits = const [],
    this.recommendation,
    this.youtube,
    this.imageUrl,
    required this.confidence,
    required this.confidencePercent,
    required this.confidenceLevel,
    required this.isHerbal,
    this.scanId,
    required this.herbItem,
  });

  /// Label string persentase akurasi, misal "95%"
  String get accuracyLabel => '$confidencePercent%';

  /// Daftar ringkas nama-nama manfaat untuk badge
  List<String> get benefitNames => benefits.map((b) => b.name).toList();

  factory ScanClassificationResult.fromJson(Map<String, dynamic> json) {
    final herbItem = HerbItem.fromJson(json);

    double conf = 0.0;
    if (json['confidence'] is num) {
      conf = (json['confidence'] as num).toDouble();
    } else if (json['confidence'] != null) {
      conf = double.tryParse(json['confidence'].toString()) ?? 0.0;
    }

    int confPercent = 0;
    if (json['confidence_percent'] is int) {
      confPercent = json['confidence_percent'] as int;
    } else if (json['confidence_percent'] != null) {
      confPercent = int.tryParse(json['confidence_percent'].toString()) ?? (conf * 100).round();
    } else {
      confPercent = (conf * 100).round();
    }

    final confLevel = json['confidence_level']?.toString() ?? 'high';
    final scanId = json['scan_id']?.toString();

    return ScanClassificationResult(
      classId: herbItem.classId,
      plantName: herbItem.name,
      latinName: herbItem.latinName,
      family: herbItem.family,
      description: herbItem.description,
      tags: herbItem.tags,
      benefits: herbItem.benefits,
      recommendation: herbItem.recommendation,
      youtube: herbItem.youtube,
      imageUrl: json['image_url']?.toString() ?? herbItem.imageUrl,
      confidence: conf,
      confidencePercent: confPercent,
      confidenceLevel: confLevel,
      isHerbal: herbItem.isHerbal,
      scanId: scanId,
      herbItem: herbItem,
    );
  }
}

/// Repository untuk memanggil API Klasifikasi Daun Herbal
class ScanRepository {
  final Dio _dio;

  ScanRepository(this._dio);

  /// Mengirim gambar ke backend POST /api/classify via FormData multipart.
  /// Mendukung baik platform Mobile/Desktop (path) maupun Web / in-memory bytes.
  Future<ScanClassificationResult> classifyLeaf({
    String? filePath,
    Uint8List? imageBytes,
    String? fileName,
    String? userId,
  }) async {
    try {
      final actualFileName = fileName ??
          (filePath != null ? filePath.split(RegExp(r'[\\/]')).last : 'leaf.jpg');

      final MultipartFile multipartFile;

      if (imageBytes != null) {
        // Mendukung web dan in-memory bytes tanpa bergantung pada dart:io File
        multipartFile = MultipartFile.fromBytes(
          imageBytes,
          filename: actualFileName,
        );
      } else if (!kIsWeb && filePath != null && filePath.isNotEmpty) {
        // Mobile / Desktop native file
        multipartFile = await MultipartFile.fromFile(
          filePath,
          filename: actualFileName,
        );
      } else {
        throw Exception('Data gambar tidak valid atau tidak ditemukan.');
      }

      final formData = FormData.fromMap({
        'image': multipartFile,
        if (userId != null && userId.isNotEmpty) 'user_id': userId,
      });

      final response = await _dio.post(
        '/api/classify',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return ScanClassificationResult.fromJson(
          response.data as Map<String, dynamic>,
        );
      } else {
        throw Exception(
          response.data?['error'] ?? 'Gagal mengklasifikasikan daun herbal.',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['error'] ??
            e.response?.data?['detail'] ??
            e.message ??
            'Koneksi server gagal saat klasifikasi daun.',
      );
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}

/// Riverpod provider untuk ScanRepository
final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ScanRepository(dio);
});

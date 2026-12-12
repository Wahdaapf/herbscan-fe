import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../katalog/models/herb_item.dart';

/// Jenis kegagalan pemindaian agar UI bisa menampilkan pesan yang tepat.
enum ScanErrorKind { rateLimit, timeout, offline, server, invalid, unknown }

/// Exception dengan pesan ramah pengguna untuk alur klasifikasi daun.
class ScanException implements Exception {
  final String message;
  final ScanErrorKind kind;

  const ScanException(this.message, [this.kind = ScanErrorKind.unknown]);

  @override
  String toString() => message;
}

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
  final bool isRealModel;
  final String? note;
  final String? rejectReason;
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
    this.isRealModel = false,
    this.note,
    this.rejectReason,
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
      confPercent =
          int.tryParse(json['confidence_percent'].toString()) ??
          (conf * 100).round();
    } else {
      confPercent = (conf * 100).round();
    }

    final confLevel = json['confidence_level']?.toString() ?? 'high';
    final scanId = json['scan_id']?.toString();
    final rawIsRealModel = json['is_real_model'];
    final isRealModel = rawIsRealModel is bool
        ? rawIsRealModel
        : rawIsRealModel?.toString().toLowerCase() == 'true';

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
      isRealModel: isRealModel,
      note: json['note']?.toString(),
      rejectReason: json['reject_reason']?.toString(),
      scanId: scanId,
      herbItem: herbItem,
    );
  }
}

/// Repository untuk memanggil API Klasifikasi Daun Herbal
class ScanRepository {
  final Dio _dio;

  ScanRepository(this._dio);

  /// Pastikan nama file selalu punya ekstensi yang dikenali backend.
  /// image_picker di iOS kadang mengembalikan `name` kosong untuk foto galeri.
  String _resolveFileName(String? fileName, String? filePath) {
    final raw = (fileName ?? '').trim().isNotEmpty
        ? fileName!.trim()
        : (filePath ?? '').split(RegExp(r'[\\/]')).last.trim();

    if (raw.isNotEmpty) {
      final baseName = raw.split(RegExp(r'[\\/]')).last.trim();
      final safeName = baseName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      if (safeName.isNotEmpty && safeName != '.') {
        final hasExtension = safeName.contains('.') && !safeName.endsWith('.');
        return hasExtension ? safeName : '$safeName.jpg';
      }
    }

    return 'leaf_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  DioMediaType _mediaTypeFor(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return DioMediaType('image', 'png');
      case 'webp':
        return DioMediaType('image', 'webp');
      default:
        return DioMediaType('image', 'jpeg');
    }
  }

  /// Mengirim gambar ke backend POST /api/classify via FormData multipart.
  /// Mendukung baik platform Mobile/Desktop (path) maupun Web / in-memory bytes.
  Future<ScanClassificationResult> classifyLeaf({
    String? filePath,
    Uint8List? imageBytes,
    String? fileName,
    String? deviceId,
  }) async {
    try {
      final actualFileName = _resolveFileName(fileName, filePath);
      final actualMediaType = _mediaTypeFor(actualFileName);

      final MultipartFile multipartFile;

      if (imageBytes != null) {
        // Mendukung web dan in-memory bytes tanpa bergantung pada dart:io File
        multipartFile = MultipartFile.fromBytes(
          imageBytes,
          filename: actualFileName,
          contentType: actualMediaType,
        );
      } else if (!kIsWeb && filePath != null && filePath.isNotEmpty) {
        // Mobile / Desktop native file
        multipartFile = await MultipartFile.fromFile(
          filePath,
          filename: actualFileName,
          contentType: actualMediaType,
        );
      } else {
        throw const ScanException(
          'Data gambar tidak valid atau tidak ditemukan.',
          ScanErrorKind.invalid,
        );
      }

      final formData = FormData.fromMap({
        'image': multipartFile,
        if (deviceId != null && deviceId.isNotEmpty) 'device_id': deviceId,
      });

      final response = await _dio.post(
        '/api/classify',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return ScanClassificationResult.fromJson(
          response.data as Map<String, dynamic>,
        );
      } else {
        throw ScanException(
          _serverMessage(response.data) ??
              'Gagal mengklasifikasikan daun herbal.',
          ScanErrorKind.server,
        );
      }
    } on ScanException {
      rethrow;
    } on DioException catch (e) {
      throw _mapDioError(e);
    } catch (e) {
      debugPrint('Scan error: $e');
      throw const ScanException(
        'Terjadi kesalahan saat memproses gambar. Coba lagi.',
        ScanErrorKind.unknown,
      );
    }
  }

  /// Mengambil pesan error dari body respons backend.
  String? _serverMessage(dynamic data) {
    if (data is Map) {
      final value = data['error'] ?? data['detail'] ?? data['message'];
      if (value != null) return value.toString();
    }
    if (data is String && data.trim().isNotEmpty) return data.trim();
    return null;
  }

  /// Menerjemahkan error Dio menjadi pesan yang bisa dipahami pengguna.
  ScanException _mapDioError(DioException e) {
    final serverMessage = _serverMessage(e.response?.data);
    final status = e.response?.statusCode;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ScanException(
          'Koneksi ke server terlalu lama. Periksa jaringan lalu coba lagi.',
          ScanErrorKind.timeout,
        );
      case DioExceptionType.connectionError:
        return const ScanException(
          'Tidak dapat terhubung ke server. Pastikan koneksi internet dan backend aktif.',
          ScanErrorKind.offline,
        );
      case DioExceptionType.badResponse:
        if (status == 429) {
          return const ScanException(
            'Batas 10 pemindaian per menit tercapai. Tunggu sebentar lalu coba lagi.',
            ScanErrorKind.rateLimit,
          );
        }
        if (status == 413) {
          return ScanException(
            serverMessage ?? 'Ukuran gambar terlalu besar. Maksimal 16 MB.',
            ScanErrorKind.invalid,
          );
        }
        if (status != null && status >= 500) {
          return const ScanException(
            'Server sedang bermasalah. Coba lagi beberapa saat lagi.',
            ScanErrorKind.server,
          );
        }
        return ScanException(
          serverMessage ??
              'Permintaan gagal diproses${status != null ? ' (kode $status)' : ''}.',
          ScanErrorKind.server,
        );
      case DioExceptionType.badCertificate:
        return const ScanException(
          'Sertifikat server tidak valid. Hubungi pengelola server.',
          ScanErrorKind.server,
        );
      case DioExceptionType.cancel:
        return const ScanException(
          'Pemindaian dibatalkan.',
          ScanErrorKind.unknown,
        );
      case DioExceptionType.unknown:
        return ScanException(
          serverMessage ??
              'Koneksi ke server gagal. Periksa jaringan lalu coba lagi.',
          ScanErrorKind.unknown,
        );
    }
  }
}

/// Riverpod provider untuk ScanRepository
final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ScanRepository(dio);
});

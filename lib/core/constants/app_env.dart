import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnv {
  AppEnv._();

  static const String _defaultBaseUrl = 'http://127.0.0.1:8000';

  /// Mengambil BASE_URL dari .env dengan fallback default ke http://127.0.0.1:8000
  /// Otomatis memetakan 127.0.0.1 / localhost ke 10.0.2.2 jika dijalankan di Android Emulator
  ///
  /// Bila `.env` gagal dimuat (mis. asset tidak ter-bundle) `dotenv.env` akan
  /// melempar `NotInitializedError`. Getter ini sengaja memakai fallback agar
  /// `dioProvider` tidak masuk ke error state permanen.
  static String get baseUrl {
    final fromEnv = dotenv.isInitialized ? dotenv.env['BASE_URL'] : null;
    String url = (fromEnv != null && fromEnv.trim().isNotEmpty)
        ? fromEnv.trim()
        : _defaultBaseUrl;
    if (!kIsWeb && Platform.isAndroid) {
      if (url.contains('127.0.0.1')) {
        url = url.replaceAll('127.0.0.1', '10.0.2.2');
      } else if (url.contains('localhost')) {
        url = url.replaceAll('localhost', '10.0.2.2');
      }
    }
    return url;
  }

  // Endpoints API
  static String get plants => '$baseUrl/api/plants';
  static String plantDetail(String classId) => '$baseUrl/api/plants/$classId';
  static String get classify => '$baseUrl/api/classify';

  /// Helper untuk URL gambar statis tanaman katalog & detail (/static/plants/{filename})
  static String plantImageUrl(String filename) {
    if (filename.startsWith('http://') || filename.startsWith('https://')) {
      return filename;
    }
    final clean = filename.startsWith('/') ? filename.substring(1) : filename;
    if (clean.startsWith('static/plants/')) {
      return '$baseUrl/$clean';
    }
    // Jika hanya filename (misal "jahe.jpg" atau "belimbing_wuluh.jpg")
    final nameOnly = clean.split(RegExp(r'[\\/]')).last;
    return '$baseUrl/static/plants/$nameOnly';
  }

  /// Helper untuk URL file gambar hasil scan / upload di folder uploads (/uploads/{filename})
  static String uploadUrl(String filename) {
    if (filename.startsWith('http://') || filename.startsWith('https://')) {
      return filename;
    }
    final clean = filename.startsWith('/') ? filename.substring(1) : filename;
    if (clean.startsWith('uploads/')) {
      return '$baseUrl/$clean';
    }
    return '$baseUrl/uploads/$clean';
  }
}

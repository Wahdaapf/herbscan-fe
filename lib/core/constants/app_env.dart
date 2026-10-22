import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnv {
  AppEnv._();

  /// Mengambil BASE_URL dari .env dengan fallback default ke http://127.0.0.1:8000
  static String get baseUrl {
    return dotenv.env['BASE_URL'] ?? 'http://127.0.0.1:8000';
  }

  // Endpoints API
  static String get plants => '$baseUrl/api/plants';
  static String plantDetail(String classId) => '$baseUrl/api/plants/$classId';
  static String get classify => '$baseUrl/api/classify';
}

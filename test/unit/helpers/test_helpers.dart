import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Alamat backend palsu untuk seluruh unit test.
const String testBaseUrl = 'http://api.test';

/// Inisialisasi environment yang dibutuhkan [AppEnv].
///
/// `HerbItem.fromJson` menurunkan URL gambar lewat `AppEnv`, sehingga dotenv
/// wajib sudah ter-load sebelum model diparsing.
void initTestEnv() {
  dotenv.testLoad(fileInput: 'BASE_URL=$testBaseUrl');
}

typedef FakeHandler =
    FutureOr<ResponseBody> Function(RequestOptions options, String? body);

/// Adapter HTTP palsu: tidak menyentuh jaringan sama sekali.
///
/// Setiap request direkam (termasuk body) sehingga test bisa memverifikasi
/// path, query parameter, method, dan isi multipart yang dikirim repository.
class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter([FakeHandler? handler]) : _handler = handler;

  FakeHandler? _handler;
  final List<RequestOptions> requests = [];
  final List<String> requestBodies = [];

  set handler(FakeHandler handler) => _handler = handler;

  RequestOptions get lastRequest => requests.last;
  String get lastBody => requestBodies.last;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);

    var body = '';
    if (requestStream != null) {
      final bytes = <int>[];
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
      body = utf8.decode(bytes, allowMalformed: true);
    }
    requestBodies.add(body);

    final handler = _handler;
    if (handler == null) {
      throw StateError('FakeHttpClientAdapter.handler belum diatur.');
    }
    return handler(options, body);
  }
}

/// Membuat [Dio] yang seluruh request-nya diarahkan ke [adapter].
Dio buildDio(FakeHttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: testBaseUrl));
  dio.httpClientAdapter = adapter;
  return dio;
}

/// Response JSON palsu.
ResponseBody jsonResponse(Object? data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    data == null ? '' : jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

/// [DioException] palsu untuk mensimulasikan kegagalan transport / status.
DioException dioError(
  RequestOptions options,
  DioExceptionType type, {
  int? statusCode,
  Object? data,
  String? message,
}) {
  return DioException(
    requestOptions: options,
    type: type,
    message: message,
    response: statusCode == null
        ? null
        : Response<dynamic>(
            requestOptions: options,
            statusCode: statusCode,
            data: data,
          ),
  );
}

/// Payload tanaman herbal minimum yang valid untuk `HerbItem.fromJson`.
Map<String, dynamic> herbJson({
  String id = 'jahe',
  String name = 'Jahe',
  String latinName = 'Zingiber officinale',
  String? kategoriId = 'herbal',
  List<String> tags = const [],
  List<dynamic> benefits = const [],
  String? description,
  String? image,
  String? imageUrl,
  int scanCount = 0,
  bool? isHerbal,
}) {
  return {
    'class_id': id,
    'name': name,
    'latin_name': latinName,
    'kategori_id': ?kategoriId,
    'tag': tags,
    'benefit': benefits,
    'description': ?description,
    'image': image ?? '$id.jpg',
    'image_url': ?imageUrl,
    'scan_count': scanCount,
    'is_herbal': ?isHerbal,
  };
}

/// Payload artikel minimum yang valid untuk `ArticleItem.fromJson`.
Map<String, dynamic> articleJson({
  String id = 'artikel-1',
  String title = 'Manfaat Jahe',
  String? description,
  String category = 'Herbal',
  String authorName = 'Redaksi',
  String? imageUrl,
  bool isBookmarked = false,
  bool isFeatured = false,
  String? content,
  String? sourceUrl,
  String? sourceName,
}) {
  return {
    'id': id,
    'title': title,
    'description': ?description,
    'category': category,
    'author_name': authorName,
    'image_url': ?imageUrl,
    'isBookmarked': isBookmarked,
    'is_featured': isFeatured,
    'content': ?content,
    'source_url': ?sourceUrl,
    'source_name': ?sourceName,
  };
}

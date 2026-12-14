# herbscan

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Testing

Proyek ini memakai `flutter_test`, padanan JUnit untuk Flutter/Dart.

```bash
flutter test                 # seluruh test
flutter test test/unit       # unit test saja
flutter test --coverage      # sekaligus menghasilkan coverage/lcov.info
```

Struktur unit test:

```
test/unit/
├── core/        # AppEnv (URL), DeviceIdentity
├── data/        # repository (Dio di-mock via HttpClientAdapter), storage bookmark
├── models/      # HerbItem, ArticleItem, HistoryItem, ScanClassificationResult
├── providers/   # Riverpod notifier: katalog, bookmark, scan, detail, history
└── helpers/     # helper bersama (env test, fake adapter, payload JSON)
```

Tidak ada dependency tambahan: `FakeHttpClientAdapter` di `test/unit/helpers/`
merekam seluruh request (path, query, body multipart) dan mengembalikan respons
palsu, sehingga test berjalan offline dan deterministik.

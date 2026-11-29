import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/scan_repository.dart';

class ScanState {
  final AsyncValue<ScanClassificationResult?> scanResult;
  final bool isScanning;
  final String? lastScannedImagePath;

  const ScanState({
    this.scanResult = const AsyncValue.data(null),
    this.isScanning = false,
    this.lastScannedImagePath,
  });

  ScanState copyWith({
    AsyncValue<ScanClassificationResult?>? scanResult,
    bool? isScanning,
    String? lastScannedImagePath,
  }) {
    return ScanState(
      scanResult: scanResult ?? this.scanResult,
      isScanning: isScanning ?? this.isScanning,
      lastScannedImagePath: lastScannedImagePath ?? this.lastScannedImagePath,
    );
  }
}

class ScanNotifier extends Notifier<ScanState> {
  @override
  ScanState build() {
    return const ScanState();
  }

  /// Mengirim gambar daun ke endpoint POST /api/classify
  /// Mendukung pengiriman path file maupun Uint8List bytes (Web & Mobile cross-platform)
  Future<ScanClassificationResult> classifyImage({
    String? filePath,
    Uint8List? imageBytes,
    String? fileName,
    String? userId,
  }) async {
    state = state.copyWith(
      isScanning: true,
      scanResult: const AsyncValue.loading(),
      lastScannedImagePath: filePath,
    );

    try {
      final repo = ref.read(scanRepositoryProvider);
      final result = await repo.classifyLeaf(
        filePath: filePath,
        imageBytes: imageBytes,
        fileName: fileName,
        userId: userId,
      );

      state = state.copyWith(
        isScanning: false,
        scanResult: AsyncValue.data(result),
      );
      return result;
    } catch (e, st) {
      state = state.copyWith(
        isScanning: false,
        scanResult: AsyncValue.error(e, st),
      );
      rethrow;
    }
  }

  void reset() {
    state = const ScanState();
  }
}

/// Provider utama untuk fitur scan tanaman herbal
final scanProvider = NotifierProvider<ScanNotifier, ScanState>(ScanNotifier.new);

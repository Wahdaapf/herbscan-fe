import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/core/storage/local_storage.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/history/providers/history_provider.dart';
import 'package:herbscan/features/katalog/providers/katalog_provider.dart';
import 'package:image_picker/image_picker.dart';
import '../data/scan_repository.dart';
import '../providers/scan_provider.dart';
import 'widgets/scan_bottom_controls.dart';
import 'widgets/scan_camera_preview.dart';
import 'widgets/scan_guide_overlay.dart';
import 'widgets/scan_result_bottom_sheet.dart';
import 'widgets/scan_top_bar.dart';
import 'widgets/scan_viewfinder_overlay.dart';

/// Halaman Scan / Kamera Pendeteksi Daun Herbal
/// Terkoneksi langsung dengan backend POST /api/classify via [scanProvider]
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  // --- Camera Controller & State ---
  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;
  bool _isCameraError = false;
  String _cameraErrorMessage = '';
  int _selectedCameraIndex = 0;

  // --- UI & Interaction States ---
  bool _isFlashOn = false;
  double _flipAngle = 0.0;
  Uint8List? _lastCapturedImageBytes;

  // --- First Open Guide ---
  static const String _guideShownKey = 'scan_guide_shown_v1';
  bool _showGuide = false;

  late final AnimationController _laserController;
  late final Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initLaserAnimation();
    _initCamera();
    _maybeShowGuide();
  }

  /// Tampilkan overlay panduan foto hanya pada pembukaan kamera pertama kali.
  Future<void> _maybeShowGuide() async {
    final shown = await LocalStorage.getString(_guideShownKey);
    if (shown == 'true' || !mounted) return;
    setState(() => _showGuide = true);
  }

  Future<void> _dismissGuide() async {
    if (!_showGuide) return;
    setState(() => _showGuide = false);
    await LocalStorage.setString(_guideShownKey, 'true');
  }

  /// Buka ulang panduan secara manual lewat tombol bantuan di top bar.
  void _showGuideManually() {
    setState(() => _showGuide = true);
  }

  void _initLaserAnimation() {
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _laserController, curve: Curves.easeInOut),
    );
  }

  /// Inisialisasi sensor kamera perangkat keras asli
  Future<void> _initCamera() async {
    setState(() {
      _isCameraError = false;
      _cameraErrorMessage = '';
    });

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _isCameraError = true;
            _cameraErrorMessage =
                'Tidak ada sensor kamera yang terdeteksi di perangkat ini.';
          });
        }
        return;
      }

      // Default pilih kamera belakang (back camera)
      _selectedCameraIndex = 0;
      for (int i = 0; i < _cameras.length; i++) {
        if (_cameras[i].lensDirection == CameraLensDirection.back) {
          _selectedCameraIndex = i;
          break;
        }
      }

      await _setupController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCameraError = true;
          _cameraErrorMessage =
              'Izin kamera belum diberikan atau sensor tidak dapat diakses ($e).';
        });
      }
    }
  }

  Future<void> _setupController(CameraDescription cameraDescription) async {
    final oldController = _cameraController;
    if (oldController != null) {
      _cameraController = null;
      await oldController.dispose();
    }

    final controller = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _isCameraError = false;
        _isFlashOn = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCameraError = true;
          _cameraErrorMessage = 'Gagal menginisialisasi kamera: $e';
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _setupController(controller.description);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _laserController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  /// Mengaktifkan atau mematikan lampu senter kamera (Flash Torch)
  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      setState(() => _isFlashOn = !_isFlashOn);
      return;
    }

    try {
      final newMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
      await controller.setFlashMode(newMode);
      setState(() {
        _isFlashOn = !_isFlashOn;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isFlashOn ? 'Flash dinyalakan' : 'Flash dimatikan'),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      setState(() => _isFlashOn = !_isFlashOn);
    }
  }

  /// Membalik kamera depan / belakang (Flip Camera)
  Future<void> _flipCamera() async {
    if (_cameras.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya satu sensor kamera yang tersedia.'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _flipAngle += math.pi;
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    });

    await _setupController(_cameras[_selectedCameraIndex]);
  }

  /// Memilih foto dari Galeri HP dan memanggil API POST /api/classify
  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 92,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      final imagePath = pickedFile.path;

      setState(() {
        _lastCapturedImageBytes = bytes;
      });

      // Panggil API POST /api/classify via scanProvider menggunakan imageBytes (aman untuk Web dan Mobile)
      final result = await ref
          .read(scanProvider.notifier)
          .classifyImage(
            filePath: imagePath,
            imageBytes: bytes,
            fileName: pickedFile.name,
          );

      final now = DateTime.now();
      final formattedDate =
          '${now.day.toString().padLeft(2, '0')} / ${now.month.toString().padLeft(2, '0')} / ${now.year}';

      // Simpan hasil ke History lokal
      final historyItem = HistoryItem(
        id: result.scanId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        plantName: result.plantName,
        latinName: result.latinName,
        accuracy: result.accuracyLabel,
        date: formattedDate,
        timestamp: now,
        imagePath: kIsWeb ? null : imagePath,
        imageUrl: result.imageUrl,
        benefits: result.benefitNames,
      );
      await ref.read(historyProvider.notifier).addHistoryItem(historyItem);
      // Segarkan daftar "Daun Herbal Popular" di beranda agar urutannya
      // mengikuti hasil scan terbaru.
      ref.invalidate(popularPlantsProvider);

      if (!mounted) return;
      ScanResultBottomSheet.show(
        context,
        plantName: result.plantName,
        latinName: result.latinName,
        confidence: result.accuracyLabel,
        benefits: result.benefitNames,
        capturedImageBytes: bytes,
        classId: result.classId,
        herbItem: result.herbItem,
        isRealModel: result.isRealModel,
        note: result.note,
      );
    } catch (e) {
      if (mounted) {
        final message = e is ScanException
            ? e.message
            : 'Gagal mengklasifikasikan gambar. Periksa koneksi lalu coba lagi.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            behavior: SnackBarBehavior.floating,
            duration: e is ScanException && e.kind == ScanErrorKind.rateLimit
                ? const Duration(seconds: 5)
                : const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Memotret daun asli dengan kamera hardware & memanggil backend POST /api/classify
  Future<void> _performScan() async {
    final scanState = ref.read(scanProvider);
    if (scanState.isScanning) return;

    Uint8List? capturedBytes;
    String? capturedPath;
    String capturedName = 'scan_leaf.jpg';

    try {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        final XFile photo = await _cameraController!.takePicture();
        capturedPath = photo.path;
        capturedName = photo.name;
        capturedBytes = await photo.readAsBytes();
      }
    } catch (e) {
      debugPrint('Error mengambil foto kamera: $e');
    }

    if (capturedBytes == null && capturedPath == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengambil foto dari kamera.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() {
      if (capturedBytes != null) {
        _lastCapturedImageBytes = capturedBytes;
      }
    });

    try {
      // Panggil backend API klasifikasi POST /api/classify dengan bytes (cross-platform)
      final result = await ref
          .read(scanProvider.notifier)
          .classifyImage(
            filePath: capturedPath,
            imageBytes: capturedBytes,
            fileName: capturedName,
          );

      final now = DateTime.now();
      final formattedDate =
          '${now.day.toString().padLeft(2, '0')} / ${now.month.toString().padLeft(2, '0')} / ${now.year}';

      // Simpan ke riwayat lokal
      final historyItem = HistoryItem(
        id: result.scanId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        plantName: result.plantName,
        latinName: result.latinName,
        accuracy: result.accuracyLabel,
        date: formattedDate,
        timestamp: now,
        imagePath: kIsWeb ? null : capturedPath,
        imageUrl: result.imageUrl,
        benefits: result.benefitNames,
      );
      await ref.read(historyProvider.notifier).addHistoryItem(historyItem);
      // Segarkan daftar "Daun Herbal Popular" di beranda agar urutannya
      // mengikuti hasil scan terbaru.
      ref.invalidate(popularPlantsProvider);

      if (!mounted) return;
      ScanResultBottomSheet.show(
        context,
        plantName: result.plantName,
        latinName: result.latinName,
        confidence: result.accuracyLabel,
        benefits: result.benefitNames,
        capturedImageBytes: capturedBytes ?? _lastCapturedImageBytes,
        classId: result.classId,
        herbItem: result.herbItem,
        isRealModel: result.isRealModel,
        note: result.note,
      );
    } catch (e) {
      if (mounted) {
        final message = e is ScanException
            ? e.message
            : 'Gagal mendeteksi daun. Periksa koneksi lalu coba lagi.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            behavior: SnackBarBehavior.floating,
            duration: e is ScanException && e.kind == ScanErrorKind.rateLimit
                ? const Duration(seconds: 5)
                : const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final boxSize = screenWidth * 0.78;
    final scanState = ref.watch(scanProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1E241F),
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. LIVE CAMERA PREVIEW ATAU FALLBACK VECTOR
            Positioned.fill(
              child: ScanCameraPreview(
                cameraController: _cameraController,
                isCameraError: _isCameraError,
                cameraErrorMessage: _cameraErrorMessage,
                onRetry: _initCamera,
                onPickGallery: _pickFromGallery,
              ),
            ),

            // 2. Subtle Vignette / Flash Overlay
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  color: _isFlashOn
                      ? Colors.yellow.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.15),
                ),
              ),
            ),

            // 3. Scan Viewfinder Frame Overlay (Target Box)
            ScanViewfinderOverlay(
              boxSize: boxSize,
              laserAnimation: _laserAnimation,
            ),

            // 4. Top App Bar (Back Button, Title, Flash)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ScanTopBar(
                isFlashOn: _isFlashOn,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/dashboard');
                  }
                },
                onToggleFlash: _toggleFlash,
                onShowGuide: _showGuideManually,
              ),
            ),

            // 5. Bottom Controls (Gallery, Shutter Scan, Flip Camera)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ScanBottomControls(
                isScanning: scanState.isScanning,
                flipAngle: _flipAngle,
                lastCapturedImageBytes: _lastCapturedImageBytes,
                onPickGallery: _pickFromGallery,
                onPerformScan: _performScan,
                onFlipCamera: _flipCamera,
              ),
            ),

            // 6. Overlay Panduan Foto (tampil sekali saat pertama buka kamera)
            if (_showGuide) ScanGuideOverlay(onDismiss: _dismissGuide),
          ],
        ),
      ),
    );
  }
}

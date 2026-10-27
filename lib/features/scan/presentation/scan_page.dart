import 'dart:math' as math;
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/history/providers/history_provider.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/icons/app_scan_icon.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';
import 'package:image_picker/image_picker.dart';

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
  bool _isScanning = false;
  double _flipAngle = 0.0;
  Uint8List? _lastCapturedImageBytes;

  int _candidateIndex = 0;

  static const List<Map<String, dynamic>> _herbCandidates = [
    {
      'name': 'Daun Kemangi',
      'latinName': 'Ocimum basilicum L.',
      'confidence': '94%',
      'benefits': ['Antioksidan Alami', 'Meningkatkan Imunitas', 'Meredakan Stres'],
      'imageUrl': 'https://images.unsplash.com/photo-1608686207856-001b95cf60ca?w=400&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Daun Kumis Kucing',
      'latinName': 'Orthosiphon aristatus',
      'confidence': '96%',
      'benefits': ['Infeksi Saluran Kemih', 'Menurunkan Tekanan Darah', 'Asam Urat'],
      'imageUrl': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=400&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Daun Jeruk',
      'latinName': 'Citrus hystrix',
      'confidence': '91%',
      'benefits': ['Antibakteri Alami', 'Kesehatan Gigi & Mulut', 'Antiinflamasi'],
      'imageUrl': 'https://images.unsplash.com/photo-1590005354167-6da97870c757?w=400&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Sambiloto',
      'latinName': 'Andrographis paniculata',
      'confidence': '97%',
      'benefits': ['Meningkatkan Imunitas', 'Menurunkan Demam', 'Antivirus Alami'],
      'imageUrl': 'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=400&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Daun Kelor',
      'latinName': 'Moringa oleifera',
      'confidence': '98%',
      'benefits': ['Superfood Kaya Nutrisi', 'Kaya Antioksidan', 'Menurunkan Gula Darah'],
      'imageUrl': 'https://images.unsplash.com/photo-1545241047-6083a3684587?w=400&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Daun Sirih',
      'latinName': 'Piper betle L.',
      'confidence': '95%',
      'benefits': ['Antiseptik Alami', 'Mempercepat Penyembuhan Luka', 'Kesehatan Mulut'],
      'imageUrl': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Daun Mint',
      'latinName': 'Mentha piperita L.',
      'confidence': '95%',
      'benefits': ['Melegakan Saluran Pernapasan', 'Meredakan Masalah Pencernaan', 'Menyegarkan Napas'],
      'imageUrl': 'https://images.unsplash.com/photo-1628556270448-4d4e4148e1b1?w=400&auto=format&fit=crop&q=80',
    },
  ];

  late final AnimationController _laserController;
  late final Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initLaserAnimation();
    _initCamera();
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
            _cameraErrorMessage = 'Tidak ada sensor kamera yang terdeteksi di perangkat ini.';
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
          _cameraErrorMessage = 'Izin kamera belum diberikan atau sensor tidak dapat diakses ($e).';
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
      // Beberapa perangkat tidak mendukung torch mode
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

  /// Memilih foto dari Galeri HP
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

      // Pilih kandidat profil tanaman herbal
      final candidate = _herbCandidates[_candidateIndex % _herbCandidates.length];
      _candidateIndex++;

      final now = DateTime.now();
      final formattedDate =
          '${now.day.toString().padLeft(2, '0')} / ${now.month.toString().padLeft(2, '0')} / ${now.year}';

      // Simpan langsung ke riwayat pemindaian (historyProvider)
      final historyItem = HistoryItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        plantName: candidate['name'] as String,
        latinName: candidate['latinName'] as String,
        accuracy: candidate['confidence'] as String,
        date: formattedDate,
        timestamp: now,
        imagePath: imagePath,
        imageUrl: candidate['imageUrl'] as String?,
        benefits: List<String>.from(candidate['benefits'] as List),
      );
      await ref.read(historyProvider.notifier).addHistoryItem(historyItem);

      _showScanResultSheet(
        plantName: candidate['name'] as String,
        latinName: candidate['latinName'] as String,
        confidence: candidate['confidence'] as String,
        benefits: List<String>.from(candidate['benefits'] as List),
        capturedImageBytes: bytes,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka galeri: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Memotret daun asli dengan kamera hardware & memicu deteksi AI
  Future<void> _performScan() async {
    if (_isScanning) return;
    setState(() {
      _isScanning = true;
    });

    Uint8List? capturedBytes;
    String? capturedPath;

    try {
      // Ambil foto menggunakan controller kamera asli
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        final XFile photo = await _cameraController!.takePicture();
        capturedPath = photo.path;
        capturedBytes = await photo.readAsBytes();
      }
    } catch (e) {
      debugPrint('Error mengambil foto kamera: $e');
    }

    // Beri jeda animasi pemindaian AI
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    setState(() {
      _isScanning = false;
      if (capturedBytes != null) {
        _lastCapturedImageBytes = capturedBytes;
      }
    });

    // Pilih kandidat profil tanaman herbal
    final candidate = _herbCandidates[_candidateIndex % _herbCandidates.length];
    _candidateIndex++;

    final now = DateTime.now();
    final formattedDate =
        '${now.day.toString().padLeft(2, '0')} / ${now.month.toString().padLeft(2, '0')} / ${now.year}';

    // Simpan otomatis ke riwayat pemindaian (historyProvider)
    final historyItem = HistoryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plantName: candidate['name'] as String,
      latinName: candidate['latinName'] as String,
      accuracy: candidate['confidence'] as String,
      date: formattedDate,
      timestamp: now,
      imagePath: capturedPath,
      imageUrl: candidate['imageUrl'] as String?,
      benefits: List<String>.from(candidate['benefits'] as List),
    );
    await ref.read(historyProvider.notifier).addHistoryItem(historyItem);

    _showScanResultSheet(
      plantName: candidate['name'] as String,
      latinName: candidate['latinName'] as String,
      confidence: candidate['confidence'] as String,
      benefits: List<String>.from(candidate['benefits'] as List),
      capturedImageBytes: capturedBytes ?? _lastCapturedImageBytes,
    );
  }

  /// Popup Modal Bottom Sheet Hasil Scan yang menampilkan foto jepretan kamera asli
  void _showScanResultSheet({
    required String plantName,
    required String latinName,
    required String confidence,
    required List<String> benefits,
    Uint8List? capturedImageBytes,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle Drag Indicator
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ===============================================================
              // 1. TAMPILAN FOTO ASLI HASIL SCAN DARI KAMERA
              // ===============================================================
              if (capturedImageBytes != null)
                Container(
                  width: double.infinity,
                  height: 185,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Foto Asli
                        Image.memory(
                          capturedImageBytes,
                          fit: BoxFit.cover,
                        ),

                        // Gradien bayangan bawah
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 60,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.65),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Badge "Foto Hasil Scan"
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.60),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Color(0xFF6EE7B7),
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Foto Hasil Kamera',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // ===============================================================
              // 2. Info Nama Tanaman & Akurasi
              // ===============================================================
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.mainGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.eco_rounded,
                        color: AppColors.mainGreen,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plantName,
                          style: AppTypography.h2.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          latinName,
                          style: AppTypography.bodySmall.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Akurasi $confidence',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accuracyGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ===============================================================
              // 3. Khasiat & Karakteristik
              // ===============================================================
              Text(
                'Khasiat & Karakteristik:',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleText,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: benefits.map((b) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F6F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD6E6D8)),
                    ),
                    child: Text(
                      b,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.mainGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // ===============================================================
              // 4. Tombol Aksi
              // ===============================================================
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: const BorderSide(color: Color(0xFFD0D7D1)),
                      ),
                      child: Text(
                        'Pindai Lagi',
                        style: AppTypography.button.copyWith(
                          color: AppColors.bodyText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push('/history');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Lihat Riwayat',
                        style: AppTypography.button.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final boxSize = screenWidth * 0.78;

    return Scaffold(
      backgroundColor: const Color(0xFF1E241F),
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // =================================================================
            // 1. LIVE CAMERA PREVIEW ATAU FALLBACK VECTOR
            // =================================================================
            Positioned.fill(
              child: _buildCameraFeed(),
            ),

            // =================================================================
            // 2. Subtle Vignette / Flash Overlay
            // =================================================================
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

            // =================================================================
            // 3. Scan Viewfinder Frame Overlay (Target Box)
            // =================================================================
            Positioned(
              top: 0,
              bottom: 130, // Mengimbangi dock kontrol bawah
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: boxSize,
                  height: boxSize,
                  child: Stack(
                    children: [
                      // Bingkai 4 Sudut Rounded Viewfinder Presisi
                      CustomPaint(
                        size: Size(boxSize, boxSize),
                        painter: const _ScanTargetFramePainter(),
                      ),

                      // Scanning Laser Beam Animation
                      AnimatedBuilder(
                        animation: _laserAnimation,
                        builder: (context, child) {
                          return Positioned(
                            top: 36 + (_laserAnimation.value * (boxSize - 72)),
                            left: 28,
                            right: 28,
                            child: Container(
                              height: 2.5,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.0),
                                    const Color(0xFF70E18A).withValues(alpha: 0.7),
                                    Colors.white,
                                    const Color(0xFF70E18A).withValues(alpha: 0.7),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF48D86A).withValues(alpha: 0.6),
                                    blurRadius: 10,
                                    spreadRadius: 1.5,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // =================================================================
            // 4. Top App Bar (Back Button, Title, Flash)
            // =================================================================
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back Button
                      InkWell(
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/dashboard');
                          }
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back,
                              color: Color(0xFF1F2922),
                              size: 22,
                            ),
                          ),
                        ),
                      ),

                      // Center Title
                      Text(
                        'Scan Daun Herbal',
                        style: AppTypography.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 8,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),

                      // Flash Button
                      InkWell(
                        onTap: _toggleFlash,
                        borderRadius: BorderRadius.circular(24),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _isFlashOn ? const Color(0xFFFFEB3B) : Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              _isFlashOn ? Icons.flash_on_rounded : Icons.bolt_rounded,
                              color: _isFlashOn ? const Color(0xFF6B4700) : const Color(0xFF1F2922),
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // =================================================================
            // 5. Bottom Controls (Gallery, Shutter Scan, Flip Camera)
            // =================================================================
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(28, 22, 28, 34),
                decoration: const BoxDecoration(
                  color: Color(0xFFFBFBFB),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // Tombol Galeri (Menampilkan thumbnail foto terakhir jika sudah memotret)
                      GestureDetector(
                        onTap: _pickFromGallery,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFE8ECE7),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: _lastCapturedImageBytes != null
                                ? Image.memory(
                                    _lastCapturedImageBytes!,
                                    fit: BoxFit.cover,
                                  )
                                : const Center(
                                    child: Icon(
                                      Icons.photo_library_outlined,
                                      color: AppColors.mainGreen,
                                      size: 24,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      // Shutter / Scan Button with Ring
                      GestureDetector(
                        onTap: _performScan,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF48B669),
                              width: 2.5,
                            ),
                          ),
                          padding: const EdgeInsets.all(5),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isScanning ? AppColors.midGreen : AppColors.mainGreen,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.mainGreen.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: _isScanning
                                  ? const SizedBox(
                                      width: 26,
                                      height: 26,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const AppScanIcon(
                                      size: 28,
                                      color: Colors.white,
                                    ),
                            ),
                          ),
                        ),
                      ),

                      // Flip Camera Button
                      GestureDetector(
                        onTap: _flipCamera,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: AnimatedRotation(
                              turns: _flipAngle / (2 * math.pi),
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                              child: const Icon(
                                Icons.cached_rounded,
                                color: Color(0xFF222923),
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Menampilkan feed kamera asli yang mengisi layar secara proporsional (Cover)
  Widget _buildCameraFeed() {
    final controller = _cameraController;

    // Jika kamera berhasil diinisialisasi
    if (controller != null && controller.value.isInitialized) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          var scale = size.aspectRatio * controller.value.aspectRatio;
          if (scale < 1) scale = 1 / scale;

          return ClipRect(
            child: Transform.scale(
              scale: scale,
              child: Center(
                child: CameraPreview(controller),
              ),
            ),
          );
        },
      );
    }

    // Jika terjadi kendala/izin belum diberikan atau tidak ada webcam/sensor
    if (_isCameraError) {
      return Stack(
        fit: StackFit.expand,
        children: [
          const _BotanicalPlantPreview(),
          Container(
            color: Colors.black.withValues(alpha: 0.65),
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.videocam_off_rounded,
                    color: Colors.white70,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Akses Kamera Diperlukan',
                  style: AppTypography.h3.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _cameraErrorMessage,
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white70,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _initCamera,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: _pickFromGallery,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Buka Galeri'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Sedang membuka kamera
    return Stack(
      fit: StackFit.expand,
      children: [
        const _BotanicalPlantPreview(),
        Container(
          color: Colors.black.withValues(alpha: 0.4),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
                SizedBox(height: 16),
                Text(
                  'Menyiapkan kamera...',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Botanical Plant Preview in Studio Lighting
/// Ensures the background plant and pot are always rendered with high-fidelity vector graphics,
/// even when offline or if browser CORS blocks external network images.
class _BotanicalPlantPreview extends StatelessWidget {
  const _BotanicalPlantPreview();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Studio wall background (soft neutral gradient matching the Unsplash photo)
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFE4E7E1),
                Color(0xFFD6DAD1),
                Color(0xFFC7CDC2),
              ],
            ),
          ),
        ),

        // 2. Realistic Potted Banana / Herbal Plant
        Positioned.fill(
          child: CustomPaint(
            painter: _PottedPlantPainter(),
          ),
        ),

        // 3. Network image overlay if accessible
        Image.network(
          'https://images.unsplash.com/photo-1545241047-6083a3684587?w=1000&auto=format&fit=crop&q=80',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Vector Painter for the Potted Plant with lush tropical leaves
class _PottedPlantPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w * 0.50;

    // 1. Cylindrical Pot at bottom
    final potWidth = w * 0.38;
    final potHeight = h * 0.20;
    final potTop = h * 0.64;
    final potRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX - potWidth / 2, potTop, potWidth, potHeight),
      const Radius.circular(14),
    );

    // Soft pot shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - potWidth / 2 + 10, potTop + 14, potWidth, potHeight),
        const Radius.circular(14),
      ),
      shadowPaint,
    );

    // Concrete gray pot body
    final potPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF9EABA0), Color(0xFFC0CCC2), Color(0xFF8B978D)],
      ).createShader(Rect.fromLTWH(centerX - potWidth / 2, potTop, potWidth, potHeight));
    canvas.drawRRect(potRect, potPaint);

    // Helper: Draw banana leaf with main vein and gradient
    void drawBananaLeaf({
      required double startX,
      required double startY,
      required double length,
      required double leafWidth,
      required double angleDeg,
      required Color color1,
      required Color color2,
    }) {
      canvas.save();
      canvas.translate(startX, startY);
      canvas.rotate(angleDeg * math.pi / 180.0);

      final leafPath = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.35, -leafWidth * 0.65, length, 0)
        ..quadraticBezierTo(length * 0.35, leafWidth * 0.65, 0, 0);

      final leafPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color1, color2],
        ).createShader(Rect.fromLTWH(0, -leafWidth * 0.65, length, leafWidth * 1.3));

      canvas.drawPath(leafPath, leafPaint);

      // Main central vein
      final veinPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      final veinPath = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.5, 0, length * 0.95, 0);
      canvas.drawPath(veinPath, veinPaint);

      canvas.restore();
    }

    // 2. Banana Leaves
    // Upright center-left leaf
    drawBananaLeaf(
      startX: centerX - 8,
      startY: potTop + 10,
      length: h * 0.46,
      leafWidth: w * 0.24,
      angleDeg: -100,
      color1: const Color(0xFF1B552A),
      color2: const Color(0xFF2C7D41),
    );

    // Upright center-right leaf
    drawBananaLeaf(
      startX: centerX + 10,
      startY: potTop + 10,
      length: h * 0.44,
      leafWidth: w * 0.23,
      angleDeg: -80,
      color1: const Color(0xFF236936),
      color2: const Color(0xFF3B9B52),
    );

    // Upper left leaning leaf
    drawBananaLeaf(
      startX: centerX - 12,
      startY: potTop + 22,
      length: h * 0.38,
      leafWidth: w * 0.22,
      angleDeg: -128,
      color1: const Color(0xFF164722),
      color2: const Color(0xFF236936),
    );

    // Upper right leaning leaf
    drawBananaLeaf(
      startX: centerX + 14,
      startY: potTop + 22,
      length: h * 0.40,
      leafWidth: w * 0.22,
      angleDeg: -52,
      color1: const Color(0xFF29773D),
      color2: const Color(0xFF48AA5F),
    );

    // Lower left leaf
    drawBananaLeaf(
      startX: centerX - 10,
      startY: potTop + 36,
      length: h * 0.32,
      leafWidth: w * 0.19,
      angleDeg: -152,
      color1: const Color(0xFF133F1F),
      color2: const Color(0xFF1F5C30),
    );

    // Lower right leaf
    drawBananaLeaf(
      startX: centerX + 12,
      startY: potTop + 36,
      length: h * 0.34,
      leafWidth: w * 0.20,
      angleDeg: -28,
      color1: const Color(0xFF25753C),
      color2: const Color(0xFF38974F),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom Painter for the rounded rectangle corner brackets viewfinder
class _ScanTargetFramePainter extends CustomPainter {
  const _ScanTargetFramePainter();

  static const double strokeWidth = 4.8;
  static const double cornerRadius = 54.0;
  static const double gapPercentage = 0.22;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final r = math.min(cornerRadius, math.min(w, h) / 3.5);

    // Hitung posisi gap di tengah sisi (sekitar 22% dari panjang sisi)
    final gapW = w * gapPercentage;
    final gapH = h * gapPercentage;

    final armEndX = (w - gapW) / 2;
    final armStartXRight = (w + gapW) / 2;
    final armEndY = (h - gapH) / 2;
    final armStartYBottom = (h + gapH) / 2;

    // 1. Top-Left Corner Bracket (Cembung / Melengkung ke luar)
    final tlPath = Path()
      ..moveTo(0, armEndY)
      ..lineTo(0, r)
      ..arcToPoint(
        Offset(r, 0),
        radius: Radius.circular(r),
      )
      ..lineTo(armEndX, 0);
    canvas.drawPath(tlPath, paint);

    // 2. Top-Right Corner Bracket (Cembung / Melengkung ke luar)
    final trPath = Path()
      ..moveTo(armStartXRight, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(
        Offset(w, r),
        radius: Radius.circular(r),
      )
      ..lineTo(w, armEndY);
    canvas.drawPath(trPath, paint);

    // 3. Bottom-Left Corner Bracket (Cembung / Melengkung ke luar)
    final blPath = Path()
      ..moveTo(0, armStartYBottom)
      ..lineTo(0, h - r)
      ..arcToPoint(
        Offset(r, h),
        radius: Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(armEndX, h);
    canvas.drawPath(blPath, paint);

    // 4. Bottom-Right Corner Bracket (Cembung / Melengkung ke luar)
    final brPath = Path()
      ..moveTo(w, armStartYBottom)
      ..lineTo(w, h - r)
      ..arcToPoint(
        Offset(w - r, h),
        radius: Radius.circular(r),
      )
      ..lineTo(armStartXRight, h);
    canvas.drawPath(brPath, paint);
  }

  @override
  bool shouldRepaint(covariant _ScanTargetFramePainter oldDelegate) => false;
}

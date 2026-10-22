import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/icons/app_scan_icon.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> with SingleTickerProviderStateMixin {
  bool _isFlashOn = false;
  bool _isFrontCamera = false;
  bool _isScanning = false;
  double _flipAngle = 0.0;

  late final AnimationController _laserController;
  late final Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _laserController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _laserController.dispose();
    super.dispose();
  }

  void _toggleFlash() {
    setState(() {
      _isFlashOn = !_isFlashOn;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isFlashOn ? 'Flash dinyalakan' : 'Flash dimatikan'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _flipCamera() {
    setState(() {
      _isFrontCamera = !_isFrontCamera;
      _flipAngle += math.pi;
    });
  }

  void _performScan() async {
    if (_isScanning) return;
    setState(() {
      _isScanning = true;
    });

    // Simulasi proses scanning AI / backend inference
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    setState(() {
      _isScanning = false;
    });

    _showScanResultSheet(
      plantName: 'Daun Pisang Hias',
      latinName: 'Musa acuminata / Strelitzia',
      confidence: '95.8%',
      benefits: ['Antioksidan Alami', 'Menjaga Kelembapan', 'Penyaring Polutan'],
    );
  }

  void _pickFromGallery() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Membuka galeri foto...'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showScanResultSheet({
    required String plantName,
    required String latinName,
    required String confidence,
    required List<String> benefits,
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
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.mainGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.eco_rounded,
                        color: AppColors.mainGreen,
                        size: 32,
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
              const SizedBox(height: 20),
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
                        context.go('/katalog');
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
                        'Lihat Katalog',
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
            // 1. Camera Viewport / Botanical Plant Studio Preview Background
            const Positioned.fill(
              child: _BotanicalPlantPreview(),
            ),

            // 2. Subtle Vignette / Lighting Overlay for contrast
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: _isFlashOn ? 0.0 : 0.12),
              ),
            ),

            // 3. Scan Viewfinder Frame Overlay (Target Box)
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

            // 4. Top App Bar (Back Button, Title, Flash)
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

            // 5. Bottom Controls (Gallery, Shutter, Flip Camera)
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
                      // Gallery Thumbnail Button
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
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                const Center(
                                  child: Icon(
                                    Icons.photo_library_outlined,
                                    color: AppColors.mainGreen,
                                    size: 24,
                                  ),
                                ),
                                Image.network(
                                  'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&auto=format&fit=crop&q=80',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                                ),
                              ],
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

    // 1. Top-Left Corner Bracket
    final tlPath = Path()
      ..moveTo(0, armEndY)
      ..lineTo(0, r)
      ..arcToPoint(
        Offset(r, 0),
        radius: Radius.circular(r),
      )
      ..lineTo(armEndX, 0);
    canvas.drawPath(tlPath, paint);

    // 2. Top-Right Corner Bracket
    final trPath = Path()
      ..moveTo(armStartXRight, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(
        Offset(w, r),
        radius: Radius.circular(r),
      )
      ..lineTo(w, armEndY);
    canvas.drawPath(trPath, paint);

    // 3. Bottom-Left Corner Bracket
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

    // 4. Bottom-Right Corner Bracket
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

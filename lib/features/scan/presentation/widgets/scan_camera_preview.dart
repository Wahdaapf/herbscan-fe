import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';
import 'scan_painters.dart';

/// Preview live camera atau fallback botanical graphic jika kamera belum aktif/error
class ScanCameraPreview extends StatelessWidget {
  final CameraController? cameraController;
  final bool isCameraError;
  final String cameraErrorMessage;
  final VoidCallback onRetry;
  final VoidCallback onPickGallery;

  const ScanCameraPreview({
    super.key,
    required this.cameraController,
    required this.isCameraError,
    required this.cameraErrorMessage,
    required this.onRetry,
    required this.onPickGallery,
  });

  @override
  Widget build(BuildContext context) {
    final controller = cameraController;

    // 1. Live Camera Preview jika siap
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

    // 2. Tampilan Error / Izin Ditolak
    if (isCameraError) {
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
                  cameraErrorMessage,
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
                      onPressed: onRetry,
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
                      onPressed: onPickGallery,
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

    // 3. Status Menyiapkan Kamera (Loading)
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

class _BotanicalPlantPreview extends StatelessWidget {
  const _BotanicalPlantPreview();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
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
        const Positioned.fill(
          child: CustomPaint(
            painter: PottedPlantPainter(),
          ),
        ),
        Image.network(
          'https://images.unsplash.com/photo-1554050857-c84a8abdb5e2?w=1000&auto=format&fit=crop&q=80',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}


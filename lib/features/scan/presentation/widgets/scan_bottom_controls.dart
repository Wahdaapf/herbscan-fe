import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/icons/app_scan_icon.dart';

/// Dock kontrol pemindaian di bagian bawah (Pilih Galeri, Tombol Shutter Scan, Balik Kamera)
class ScanBottomControls extends StatelessWidget {
  final bool isScanning;
  final double flipAngle;
  final Uint8List? lastCapturedImageBytes;
  final VoidCallback onPickGallery;
  final VoidCallback onPerformScan;
  final VoidCallback onFlipCamera;

  const ScanBottomControls({
    super.key,
    required this.isScanning,
    required this.flipAngle,
    required this.lastCapturedImageBytes,
    required this.onPickGallery,
    required this.onPerformScan,
    required this.onFlipCamera,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
              onTap: onPickGallery,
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
                  child: lastCapturedImageBytes != null
                      ? Image.memory(
                          lastCapturedImageBytes!,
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
              onTap: onPerformScan,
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
                    color: isScanning ? AppColors.midGreen : AppColors.mainGreen,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mainGreen.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isScanning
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
              onTap: onFlipCamera,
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
                    turns: flipAngle / (2 * math.pi),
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
    );
  }
}


import 'package:flutter/material.dart';
import 'scan_painters.dart';

/// Overlay Viewfinder Target Pemindaian (Kotak sudut melengkung + animasi laser scanning)
class ScanViewfinderOverlay extends StatelessWidget {
  final double boxSize;
  final Animation<double> laserAnimation;

  const ScanViewfinderOverlay({
    super.key,
    required this.boxSize,
    required this.laserAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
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
                painter: const ScanTargetFramePainter(),
              ),

              // Scanning Laser Beam Animation
              AnimatedBuilder(
                animation: laserAnimation,
                builder: (context, child) {
                  return Positioned(
                    top: 36 + (laserAnimation.value * (boxSize - 72)),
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
    );
  }
}


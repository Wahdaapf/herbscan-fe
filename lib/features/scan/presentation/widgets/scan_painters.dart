import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Painter untuk bingkai sudut melengkung pada viewfinder pemindai daun
class ScanTargetFramePainter extends CustomPainter {
  const ScanTargetFramePainter();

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
  bool shouldRepaint(covariant ScanTargetFramePainter oldDelegate) => false;
}

/// Painter vektor untuk tanaman hias dalam pot sebagai fallback saat kamera offline/preview
class PottedPlantPainter extends CustomPainter {
  const PottedPlantPainter();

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


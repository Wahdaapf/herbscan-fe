import 'package:flutter/material.dart';

/// Komponen icon scanner HerbScan berupa viewfinder dengan garis laser horizontal di tengahnya.
/// Menyesuaikan dengan standar desain tombol scan resmi HerbScan.
class AppScanIcon extends StatelessWidget {
  final double size;
  final Color color;
  final double? strokeWidth;

  const AppScanIcon({
    super.key,
    this.size = 24,
    this.color = Colors.white,
    this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    final sw = strokeWidth ?? (size * 0.10).clamp(1.8, 3.2);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _ScanIconPainter(
          color: color,
          strokeWidth: sw,
        ),
      ),
    );
  }
}

class _ScanIconPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _ScanIconPainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final halfStroke = strokeWidth / 2;
    final w = size.width - strokeWidth;
    final h = size.height - strokeWidth;

    final cornerArm = size.width * 0.28;
    final radius = size.width * 0.14;

    canvas.save();
    canvas.translate(halfStroke, halfStroke);

    // 1. Top-Left Corner
    final tlPath = Path()
      ..moveTo(0, cornerArm)
      ..lineTo(0, radius)
      ..arcToPoint(Offset(radius, 0), radius: Radius.circular(radius))
      ..lineTo(cornerArm, 0);
    canvas.drawPath(tlPath, paint);

    // 2. Top-Right Corner
    final trPath = Path()
      ..moveTo(w - cornerArm, 0)
      ..lineTo(w - radius, 0)
      ..arcToPoint(Offset(w, radius), radius: Radius.circular(radius))
      ..lineTo(w, cornerArm);
    canvas.drawPath(trPath, paint);

    // 3. Bottom-Left Corner
    final blPath = Path()
      ..moveTo(0, h - cornerArm)
      ..lineTo(0, h - radius)
      ..arcToPoint(Offset(radius, h), radius: Radius.circular(radius))
      ..lineTo(cornerArm, h);
    canvas.drawPath(blPath, paint);

    // 4. Bottom-Right Corner
    final brPath = Path()
      ..moveTo(w - cornerArm, h)
      ..lineTo(w - radius, h)
      ..arcToPoint(Offset(w, h - radius), radius: Radius.circular(radius))
      ..lineTo(w, h - cornerArm);
    canvas.drawPath(brPath, paint);

    // 5. Horizontal Center Scan Line
    final midY = h / 2;
    canvas.drawLine(
      Offset(0, midY),
      Offset(w, midY),
      paint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScanIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

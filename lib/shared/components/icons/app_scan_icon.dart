import 'package:flutter/material.dart';

/// Komponen icon scanner HerbScan berupa viewfinder dengan garis laser horizontal di tengahnya.
/// Dikonversi langsung dari vektor SVG resmi Figma (viewfinder + garis laser terstandar).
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
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _ScanIconPainter(color: color),
      ),
    );
  }
}

class _ScanIconPainter extends CustomPainter {
  final Color color;

  static final Path _iconPath = _buildPath();

  const _ScanIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);
    canvas.drawPath(_iconPath, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScanIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }

  static Path _buildPath() {
    final path = Path();

    // 1. Top-Left Corner Bracket
    path.moveTo(1.7190, 8.5000);
    path.lineTo(3.2500, 8.5000);
    path.cubicTo(3.3700, 8.5000, 3.4690, 8.4016, 3.4690, 8.2812);
    path.lineTo(3.4690, 3.4688);
    path.lineTo(8.2810, 3.4688);
    path.cubicTo(8.4020, 3.4688, 8.5000, 3.3703, 8.5000, 3.2500);
    path.lineTo(8.5000, 1.7188);
    path.cubicTo(8.5000, 1.5984, 8.4020, 1.5000, 8.2810, 1.5000);
    path.lineTo(3.3590, 1.5000);
    path.cubicTo(2.3310, 1.5000, 1.5000, 2.3313, 1.5000, 3.3594);
    path.lineTo(1.5000, 8.2812);
    path.cubicTo(1.5000, 8.4016, 1.5980, 8.5000, 1.7190, 8.5000);
    path.close();

    // 2. Top-Right Corner Bracket
    path.moveTo(15.7190, 3.4688);
    path.lineTo(20.5310, 3.4688);
    path.lineTo(20.5310, 8.2812);
    path.cubicTo(20.5310, 8.4016, 20.6300, 8.5000, 20.7500, 8.5000);
    path.lineTo(22.2810, 8.5000);
    path.cubicTo(22.4020, 8.5000, 22.5000, 8.4016, 22.5000, 8.2812);
    path.lineTo(22.5000, 3.3594);
    path.cubicTo(22.5000, 2.3313, 21.6690, 1.5000, 20.6410, 1.5000);
    path.lineTo(15.7190, 1.5000);
    path.cubicTo(15.5980, 1.5000, 15.5000, 1.5984, 15.5000, 1.7188);
    path.lineTo(15.5000, 3.2500);
    path.cubicTo(15.5000, 3.3703, 15.5980, 3.4688, 15.7190, 3.4688);
    path.close();

    // 3. Bottom-Left Corner Bracket
    path.moveTo(8.2810, 20.5312);
    path.lineTo(3.4690, 20.5312);
    path.lineTo(3.4690, 15.7188);
    path.cubicTo(3.4690, 15.5984, 3.3700, 15.5000, 3.2500, 15.5000);
    path.lineTo(1.7190, 15.5000);
    path.cubicTo(1.5980, 15.5000, 1.5000, 15.5984, 1.5000, 15.7188);
    path.lineTo(1.5000, 20.6406);
    path.cubicTo(1.5000, 21.6688, 2.3310, 22.5000, 3.3590, 22.5000);
    path.lineTo(8.2810, 22.5000);
    path.cubicTo(8.4020, 22.5000, 8.5000, 22.4016, 8.5000, 22.2812);
    path.lineTo(8.5000, 20.7500);
    path.cubicTo(8.5000, 20.6297, 8.4020, 20.5312, 8.2810, 20.5312);
    path.close();

    // 4. Bottom-Right Corner Bracket
    path.moveTo(22.2810, 15.5000);
    path.lineTo(20.7500, 15.5000);
    path.cubicTo(20.6300, 15.5000, 20.5310, 15.5984, 20.5310, 15.7188);
    path.lineTo(20.5310, 20.5312);
    path.lineTo(15.7190, 20.5312);
    path.cubicTo(15.5980, 20.5312, 15.5000, 20.6297, 15.5000, 20.7500);
    path.lineTo(15.5000, 22.2812);
    path.cubicTo(15.5000, 22.4016, 15.5980, 22.5000, 15.7190, 22.5000);
    path.lineTo(20.6410, 22.5000);
    path.cubicTo(21.6690, 22.5000, 22.5000, 21.6688, 22.5000, 20.6406);
    path.lineTo(22.5000, 15.7188);
    path.cubicTo(22.5000, 15.5984, 22.4020, 15.5000, 22.2810, 15.5000);
    path.close();

    // 5. Center Horizontal Scan Laser Line
    path.moveTo(22.7190, 11.0156);
    path.lineTo(1.2810, 11.0156);
    path.cubicTo(1.1610, 11.0156, 1.0620, 11.1141, 1.0620, 11.2344);
    path.lineTo(1.0620, 12.7656);
    path.cubicTo(1.0620, 12.8859, 1.1610, 12.9844, 1.2810, 12.9844);
    path.lineTo(22.7190, 12.9844);
    path.cubicTo(22.8390, 12.9844, 22.9380, 12.8859, 22.9380, 12.7656);
    path.lineTo(22.9380, 11.2344);
    path.cubicTo(22.9380, 11.1141, 22.8390, 11.0156, 22.7190, 11.0156);
    path.close();

    return path;
  }
}

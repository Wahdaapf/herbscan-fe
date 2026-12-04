import 'package:flutter/material.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Top App Bar untuk Halaman Scan (Back button, judul di tengah, tombol bantuan & flash)
class ScanTopBar extends StatelessWidget {
  final bool isFlashOn;
  final VoidCallback onBack;
  final VoidCallback onToggleFlash;
  final VoidCallback onShowGuide;

  const ScanTopBar({
    super.key,
    required this.isFlashOn,
    required this.onBack,
    required this.onToggleFlash,
    required this.onShowGuide,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            // Back Button
            InkWell(
              onTap: onBack,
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
            Expanded(
              child: Text(
                'Scan Daun Herbal',
                textAlign: TextAlign.center,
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
            ),

            // Guide / Help Button
            InkWell(
              onTap: onShowGuide,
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
                    Icons.help_outline_rounded,
                    color: Color(0xFF1F2922),
                    size: 24,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Flash Button
            InkWell(
              onTap: onToggleFlash,
              borderRadius: BorderRadius.circular(24),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isFlashOn ? const Color(0xFFFFEB3B) : Colors.white,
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
                    isFlashOn ? Icons.flash_on_rounded : Icons.bolt_rounded,
                    color: isFlashOn ? const Color(0xFF6B4700) : const Color(0xFF1F2922),
                    size: 24,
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


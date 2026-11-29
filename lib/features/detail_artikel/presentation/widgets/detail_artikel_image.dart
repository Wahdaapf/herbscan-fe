import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Widget Gambar Cover untuk Halaman Detail Artikel
/// Dilengkapi indikator loading dan penanganan fallback saat error.
class DetailArtikelImage extends StatelessWidget {
  final String imageUrl;

  const DetailArtikelImage({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        height: 215,
        color: const Color(0xFFE2E8F0),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: const Color(0xFFE2E8F0),
              child: const Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.mainGreen,
                    ),
                  ),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFF0F172A),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      size: 42,
                      color: Color(0xFFEF4444),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Visualisasi Anatomi Jantung',
                      style: AppTypography.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';

/// Widget Foto/Gambar Tanaman untuk Detail Tanaman
class DetailTanamanImage extends StatelessWidget {
  final String imageUrl;

  const DetailTanamanImage({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 220,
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
              color: const Color(0xFFF1F5F9),
              child: const Center(
                child: Icon(
                  Icons.eco_rounded,
                  size: 54,
                  color: AppColors.mainGreen,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


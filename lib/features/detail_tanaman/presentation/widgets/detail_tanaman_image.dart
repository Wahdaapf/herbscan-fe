import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';

/// Widget Hero Image Tanaman yang tampil full-bleed di bagian atas layar
class DetailTanamanImage extends StatelessWidget {
  final String imageUrl;
  final double height;

  const DetailTanamanImage({
    super.key,
    required this.imageUrl,
    this.height = 310,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: const Color(0xFFE2E8F0),
            child: const Center(
              child: SizedBox(
                width: 32,
                height: 32,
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
            color: const Color(0xFFE2E8F0),
            child: const Center(
              child: Icon(
                Icons.eco_rounded,
                size: 64,
                color: AppColors.mainGreen,
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Widget Header untuk Halaman Detail Artikel
/// Berisi tombol kembali (back) dan judul artikel yang berada di tengah.
class DetailArtikelHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const DetailArtikelHeader({
    super.key,
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            onPressed: onBack,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.titleText,
              size: 24,
            ),
            splashRadius: 22,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            // Tidak menggunakan maxLines atau overflow ellipsis agar judul panjang tidak terpotong
            style: AppTypography.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.titleText,
              height: 1.35,
            ),
          ),
        ),
        // Spacer penyeimbang tombol back (44px + 4px = 48px) agar judul presisi berada di tengah wrapper
        const SizedBox(width: 48),
      ],
    );
  }
}


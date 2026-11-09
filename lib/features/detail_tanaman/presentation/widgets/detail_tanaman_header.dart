import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Header Halaman Detail Tanaman dengan tombol back dan judul di tengah
class DetailTanamanHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const DetailTanamanHeader({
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
            style: AppTypography.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.titleText,
              height: 1.3,
            ),
          ),
        ),
        // Spacer penyeimbang tombol back (44px + 4px = 48px) agar judul tetap presisi di tengah
        const SizedBox(width: 48),
      ],
    );
  }
}

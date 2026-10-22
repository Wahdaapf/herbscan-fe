import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Banner hijau penanda verifikasi standar Farmakope BPOM & WHO
class KatalogVerifiedBanner extends StatelessWidget {
  const KatalogVerifiedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.accentGreen,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFD9F4A4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.mainGreen.withValues(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.verified_outlined,
                  color: AppColors.mainGreen,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Telah Terverifikasi Farmakope',
                    style: AppTypography.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mainGreenHover,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Rujukan standar herbal resmi BPOM & WHO',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF2C5628),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

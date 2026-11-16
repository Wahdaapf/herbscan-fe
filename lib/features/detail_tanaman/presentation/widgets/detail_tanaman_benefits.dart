import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_special_text.dart';
import '../../../../shared/components/typography/app_typography.dart';
import '../../../katalog/models/herb_item.dart';

/// Widget List Manfaat & Khasiat Tanaman
class DetailTanamanBenefits extends StatelessWidget {
  final List<HerbBenefitItem> benefits;

  const DetailTanamanBenefits({
    super.key,
    required this.benefits,
  });

  IconData _resolveBenefitIcon(String iconKey, String benefitName) {
    final lowerKey = '$iconKey $benefitName'.toLowerCase();
    if (lowerKey.contains('imun') ||
        lowerKey.contains('shield') ||
        lowerKey.contains('virus') ||
        lowerKey.contains('bakteri')) {
      return Icons.security_rounded;
    } else if (lowerKey.contains('gula') ||
        lowerKey.contains('sugar') ||
        lowerKey.contains('darah') ||
        lowerKey.contains('water') ||
        lowerKey.contains('drop')) {
      return Icons.water_drop_outlined;
    } else if (lowerKey.contains('jantung') ||
        lowerKey.contains('kardio') ||
        lowerKey.contains('kolesterol') ||
        lowerKey.contains('heart')) {
      return Icons.volunteer_activism_outlined;
    } else if (lowerKey.contains('ibu') ||
        lowerKey.contains('asi') ||
        lowerKey.contains('anak') ||
        lowerKey.contains('nutrisi') ||
        lowerKey.contains('baby')) {
      return Icons.sentiment_satisfied_alt_outlined;
    } else if (lowerKey.contains('cerna') ||
        lowerKey.contains('lambung') ||
        lowerKey.contains('perut')) {
      return Icons.healing_rounded;
    }
    return Icons.spa_outlined;
  }

  @override
  Widget build(BuildContext context) {
    if (benefits.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul & Subjudul Seksi
        Text(
          'Manfaat dan Khasiat',
          style: AppTypography.plusJakartaSans(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppColors.titleText,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Divalidasi jurnal farmakologi herbal',
          style: AppTypography.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 12),

        // List Kartu Manfaat
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: benefits.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final benefit = benefits[index];
            final iconData = _resolveBenefitIcon(benefit.icon, benefit.name);

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1F5F9)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon dalam kotak rounded hijau muda
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(
                        iconData,
                        size: 22,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Teks Judul & Deskripsi Manfaat
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          benefit.name,
                          style: AppTypography.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.titleText,
                          ),
                        ),
                        if (benefit.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            benefit.description,
                            style: AppTypography.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF64748B),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Fallback / Kompatibilitas widget Deskripsi Tanaman
class DetailTanamanDescription extends StatelessWidget {
  final String description;

  const DetailTanamanDescription({
    super.key,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    if (description.trim().isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Deskripsi',
          style: AppTypography.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.titleText,
          ),
        ),
        const SizedBox(height: 8),
        AppSpecialText(
          text: description,
          style: AppTypography.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF475569),
            height: 1.58,
          ),
          textAlign: TextAlign.justify,
          paragraphSpacing: 10.0,
        ),
      ],
    );
  }
}

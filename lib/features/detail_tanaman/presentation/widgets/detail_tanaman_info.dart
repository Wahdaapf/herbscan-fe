import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_special_text.dart';
import '../../../../shared/components/typography/app_typography.dart';
import '../../../katalog/models/herb_item.dart';

/// Card Informasi Utama Tanaman:
/// Berisi Nama, Latin, Bookmark, Tag Pills, Famili, dan Deskripsi
class DetailTanamanInfo extends StatelessWidget {
  final HerbItem plant;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;

  const DetailTanamanInfo({
    super.key,
    required this.plant,
    required this.isBookmarked,
    required this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header: Nama & Latin + Tombol Bookmark
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.titleText,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      plant.latinName,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Tombol Bookmark Icon
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onBookmarkTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isBookmarked
                          ? AppColors.mainGreen
                          : const Color(0xFF64748B),
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 2. Baris Tag Pills (Kiri) & Family (Kanan)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tags dalam Badge Pil Biru Muda
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: plant.tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF), // Soft Blue
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tag,
                        style: AppTypography.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2563EB), // Vibrant Blue
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Family di sisi kanan
              if (plant.family != null && plant.family!.trim().isNotEmpty) ...[
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Family',
                      style: AppTypography.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plant.family!,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.titleText,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),

          // 3. Seksi Deskripsi Tanaman
          if (plant.description != null &&
              plant.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 22),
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
              text: plant.description!,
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
        ],
      ),
    );
  }
}

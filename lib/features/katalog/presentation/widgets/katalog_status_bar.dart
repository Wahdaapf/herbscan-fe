import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Baris status yang menampilkan jumlah tanaman dan dropdown pengurutan (Sort)
class KatalogStatusBar extends StatelessWidget {
  final int count;
  final String selectedSort;
  final ValueChanged<String> onSortChanged;

  const KatalogStatusBar({
    super.key,
    required this.count,
    required this.selectedSort,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.black,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                '$count Tanaman Tersedia',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            initialValue: selectedSort,
            onSelected: onSortChanged,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'Popular',
                child: Text(
                  'Popular',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.titleText,
                    fontWeight: selectedSort == 'Popular'
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
              PopupMenuItem(
                value: 'A-Z',
                child: Text(
                  'A-Z',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.titleText,
                    fontWeight: selectedSort == 'A-Z'
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
              PopupMenuItem(
                value: 'Z-A',
                child: Text(
                  'Z-A',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.titleText,
                    fontWeight: selectedSort == 'Z-A'
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedSort,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

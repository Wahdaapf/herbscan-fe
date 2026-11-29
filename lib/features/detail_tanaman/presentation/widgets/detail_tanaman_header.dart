import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';

/// Tombol Back Melayang (Floating Circular Back Button) di atas Hero Image
class DetailTanamanBackButton extends StatelessWidget {
  final VoidCallback onBack;

  const DetailTanamanBackButton({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onBack,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.arrow_back_rounded,
              color: AppColors.titleText,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// Fallback / Kompatibilitas header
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
    return DetailTanamanBackButton(onBack: onBack);
  }
}

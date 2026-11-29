import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_special_text.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Widget Konten Teks untuk Halaman Detail Artikel
/// Menggunakan [AppSpecialText] untuk memformat markdown, bold, callout, italic, dll.
class DetailArtikelContent extends StatelessWidget {
  final String content;

  const DetailArtikelContent({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return AppSpecialText(
      text: content,
      style: AppTypography.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: AppColors.bodyText,
        height: 1.62,
        letterSpacing: 0.1,
      ),
      textAlign: TextAlign.justify,
      paragraphSpacing: 18.0,
    );
  }
}


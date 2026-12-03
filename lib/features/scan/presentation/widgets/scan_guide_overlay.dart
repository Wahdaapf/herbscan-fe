import 'package:flutter/material.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Overlay panduan memindai daun yang muncul sekali saat pertama kali membuka kamera.
/// Berisi rekomendasi foto agar hasil klasifikasi backend lebih akurat.
class ScanGuideOverlay extends StatelessWidget {
  final VoidCallback onDismiss;

  const ScanGuideOverlay({
    super.key,
    required this.onDismiss,
  });

  static const List<(IconData, String, String)> _tips = [
    (
      Icons.spa_rounded,
      'Satu daun utuh',
      'Fokus pada satu lembar daun, bukan beberapa daun sekaligus.',
    ),
    (
      Icons.crop_free_rounded,
      'Isi bingkai pemindai',
      'Posisikan daun memenuhi kotak scan dan tidak terpotong.',
    ),
    (
      Icons.wb_sunny_rounded,
      'Cahaya cukup terang',
      'Hindari bayangan gelap, backlight, atau pantulan cahaya.',
    ),
    (
      Icons.blur_off_rounded,
      'Kamera stabil & fokus',
      'Tahan kamera agar daun tidak blur dan teksturnya terlihat jelas.',
    ),
    (
      Icons.wallpaper_rounded,
      'Latar polos',
      'Gunakan latar sederhana, hindari banyak objek lain di belakang daun.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onDismiss,
        child: Container(
          color: Colors.black.withValues(alpha: 0.55),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: GestureDetector(
            onTap: () {},
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.mainGreen,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.center_focus_strong_rounded,
                            color: Colors.white,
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
                              'Tips Memindai Daun',
                              style: AppTypography.h3.copyWith(fontSize: 17),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Agar hasil deteksi lebih akurat',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ..._tips.map(
                    (tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF7EE),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              tip.$1,
                              size: 17,
                              color: AppColors.mainGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tip.$2,
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.titleText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tip.$3,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.subtitleText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onDismiss,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainGreen,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Mengerti',
                        style: AppTypography.button.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

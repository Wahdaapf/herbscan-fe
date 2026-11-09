import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Widget Kolom Video Tutorial Youtube Terkait
/// Sesuai desain: Header icon youtube merah & teks "Video Tutorial Terkait",
/// Thumbnail video dengan tombol play merah di tengah, judul video, dan channel info.
class DetailTanamanYoutube extends StatelessWidget {
  final String youtubeUrl;
  final String plantName;

  const DetailTanamanYoutube({
    super.key,
    required this.youtubeUrl,
    required this.plantName,
  });

  /// Ekstraksi YouTube Video ID dari berbagai format link
  String? _extractVideoId(String url) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return null;

    final regExp = RegExp(
      r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(cleanUrl);
    if (match != null && match.groupCount >= 1) {
      return match.group(1);
    }
    return null;
  }

  Future<void> _launchYoutube(BuildContext context) async {
    final cleanUrl = youtubeUrl.trim();
    if (cleanUrl.isEmpty) return;

    final uri = Uri.tryParse(
      cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')
          ? cleanUrl
          : 'https://$cleanUrl',
    );

    if (uri != null) {
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched && context.mounted) {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak dapat membuka link YouTube')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (youtubeUrl.trim().isEmpty) return const SizedBox.shrink();

    final videoId = _extractVideoId(youtubeUrl);
    final thumbnailUrl = videoId != null
        ? 'https://img.youtube.com/vi/$videoId/hqdefault.jpg'
        : 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=800&auto=format&fit=crop&q=80';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEFF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon YouTube Merah & Teks "Video Tutorial Terkait"
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF0000).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(
                    Icons.play_circle_filled_rounded,
                    color: Color(0xFFFF0000),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Video Tutorial Terkait',
                style: AppTypography.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Card Video Thumbnail yang dapat diklik
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _launchYoutube(context),
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gambar Thumbnail dengan Tombol Play Merah di Tengah
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 175,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: const Color(0xFF1E293B),
                                child: const Center(
                                  child: Icon(
                                    Icons.video_library_rounded,
                                    size: 48,
                                    color: Colors.white54,
                                  ),
                                ),
                              );
                            },
                          ),
                          // Overlay gelap halus
                          Container(
                            color: Colors.black.withValues(alpha: 0.15),
                          ),
                          // Tombol Play Merah Bulat di Tengah
                          Center(
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE50914),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Judul Video Tutorial
                  Text(
                    'Cara Tepat Merebus & Mengolah $plantName Agar Nutrisi Tidak Hilang',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                      height: 1.35,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Info Tambahan Channel & View
                  Row(
                    children: [
                      Text(
                        'Dapur Herbal Sehat',
                        style: AppTypography.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: Color(0xFF64748B),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Video Edukasi',
                        style: AppTypography.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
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


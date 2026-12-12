import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../shared/components/colors/app_colors.dart';
import '../../../../shared/components/typography/app_typography.dart';

/// Tautan ke artikel asli di situs sumber.
class DetailArtikelSourceLink extends StatelessWidget {
  final String url;
  final String sourceName;

  const DetailArtikelSourceLink({
    super.key,
    required this.url,
    this.sourceName = '',
  });

  Future<void> _openSource(BuildContext context) async {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return;

    final uri = Uri.tryParse(cleanUrl);
    if (uri == null) return;

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka tautan artikel')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) return const SizedBox.shrink();

    final label = sourceName.trim().isEmpty ? 'sumber asli' : sourceName.trim();
    final host = Uri.tryParse(url)?.host.replaceFirst('www.', '') ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openSource(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF1FBF0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDCEBD8)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.mainGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.open_in_new_rounded,
                  size: 19,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Baca artikel asli di $label',
                      style: AppTypography.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.mainGreen,
                      ),
                    ),
                    if (host.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        host,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.mainGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

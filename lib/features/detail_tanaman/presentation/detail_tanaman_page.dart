import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/components/colors/app_colors.dart';
import '../../../shared/components/typography/app_typography.dart';
import '../../katalog/models/herb_item.dart';
import '../providers/detail_tanaman_provider.dart';
import 'widgets/detail_tanaman_benefits.dart';
import 'widgets/detail_tanaman_header.dart';
import 'widgets/detail_tanaman_image.dart';
import 'widgets/detail_tanaman_info.dart';
import 'widgets/detail_tanaman_recommendation.dart';
import 'widgets/detail_tanaman_youtube.dart';

/// Halaman Detail Tanaman Herbal
/// Mengambil detail dari API backend `GET /api/plants/{class_id}`
/// dengan navigasi berbasis URL parameter `class_id`.
class DetailTanamanPage extends ConsumerStatefulWidget {
  final String classId;
  final HerbItem? initialPlant;

  const DetailTanamanPage({
    super.key,
    required this.classId,
    this.initialPlant,
  });

  @override
  ConsumerState<DetailTanamanPage> createState() => _DetailTanamanPageState();
}

class _DetailTanamanPageState extends ConsumerState<DetailTanamanPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(detailTanamanProvider.notifier).loadDetail(
            widget.classId,
            initialData: widget.initialPlant,
          );
    });
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/katalog');
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailState = ref.watch(detailTanamanProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final contentWidth = screenWidth * 0.90;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFBFBFB),
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              child: detailState.plant.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.mainGreen),
                  ),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat detail tanaman',
                        style: AppTypography.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.titleText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: AppTypography.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.bodyText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref
                              .read(detailTanamanProvider.notifier)
                              .loadDetail(widget.classId);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mainGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
                data: (plant) {
                  final activePlant = plant ?? widget.initialPlant;
                  if (activePlant == null) {
                    return Center(
                      child: Text(
                        'Data tanaman tidak ditemukan',
                        style: AppTypography.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),

                        // Header Tombol Back & Judul di Tengah
                        DetailTanamanHeader(
                          title: activePlant.name,
                          onBack: _handleBack,
                        ),

                        const SizedBox(height: 20),

                        // Foto Tanaman
                        DetailTanamanImage(imageUrl: activePlant.imageUrl),

                        const SizedBox(height: 16),

                        // Info Dasar (Nama, Latin, Famili, Bookmark di posisi bekas label herbal, Tags)
                        DetailTanamanInfo(
                          plant: activePlant,
                          isBookmarked: detailState.isBookmarked,
                          onBookmarkTap: () {
                            ref
                                .read(detailTanamanProvider.notifier)
                                .toggleBookmark();
                          },
                        ),

                        if (activePlant.description != null &&
                            activePlant.description!.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          DetailTanamanDescription(
                            description: activePlant.description!,
                          ),
                        ],

                        if (activePlant.benefits.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          DetailTanamanBenefits(benefits: activePlant.benefits),
                        ],

                        if (activePlant.recommendation != null) ...[
                          const SizedBox(height: 20),
                          DetailTanamanRecommendation(
                            recommendation: activePlant.recommendation!,
                          ),
                        ],

                        if (activePlant.youtube != null &&
                            activePlant.youtube!.trim().isNotEmpty) ...[
                          const SizedBox(height: 20),
                          DetailTanamanYoutube(
                            youtubeUrl: activePlant.youtube!,
                            plantName: activePlant.name,
                          ),
                        ],

                        const SizedBox(height: 48),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

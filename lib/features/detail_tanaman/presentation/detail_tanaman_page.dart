import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/components/colors/app_colors.dart';
import '../../../shared/components/typography/app_typography.dart';
import '../../katalog/models/herb_item.dart';
import '../../bookmark/providers/bookmark_provider.dart';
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
    final topPadding = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFBFBFB),
        body: detailState.plant.when(
          loading: () => Stack(
            children: [
              const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.mainGreen),
                ),
              ),
              Positioned(
                top: topPadding + 12,
                left: 16,
                child: DetailTanamanBackButton(onBack: _handleBack),
              ),
            ],
          ),
          error: (error, stack) => Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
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
              ),
              Positioned(
                top: topPadding + 12,
                left: 16,
                child: DetailTanamanBackButton(onBack: _handleBack),
              ),
            ],
          ),
          data: (plant) {
            final activePlant = plant ?? widget.initialPlant;
            if (activePlant == null) {
              return Stack(
                children: [
                  Center(
                    child: Text(
                      'Data tanaman tidak ditemukan',
                      style: AppTypography.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Positioned(
                    top: topPadding + 12,
                    left: 16,
                    child: DetailTanamanBackButton(onBack: _handleBack),
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Stack(
                children: [
                  // 1. Hero Image Tanaman di Bagian Paling Atas (Full Bleed)
                  DetailTanamanImage(
                    imageUrl: activePlant.catalogImageUrl,
                    height: 320,
                  ),

                  // 2. Konten Informasi & Seksi Kartu yang Overlap di Atas Hero Image
                  Padding(
                    padding: EdgeInsets.only(
                      top: 275,
                      left: screenWidth * 0.05,
                      right: screenWidth * 0.05,
                      bottom: 48,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card 1: Nama, Latin, Bookmark, Tag Pills, Famili, & Deskripsi
                        DetailTanamanInfo(
                          plant: activePlant,
                          isBookmarked: ref
                              .watch(bookmarkProvider)
                              .isHerbBookmarked(activePlant.id),
                          onBookmarkTap: () {
                            ref
                                .read(bookmarkProvider.notifier)
                                .toggleHerbBookmark(activePlant);
                            ref
                                .read(detailTanamanProvider.notifier)
                                .toggleBookmark();
                          },
                        ),

                        // Card 2: List Manfaat dan Khasiat
                        if (activePlant.benefits.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          DetailTanamanBenefits(
                            benefits: activePlant.benefits,
                          ),
                        ],

                        // Card 3: Rekomendasi Olahan / Resep Ramuan
                        if (activePlant.recommendation != null) ...[
                          const SizedBox(height: 22),
                          DetailTanamanRecommendation(
                            recommendation: activePlant.recommendation!,
                          ),
                        ],

                        // Card 4: Video Tutorial Terkait
                        if (activePlant.youtube != null &&
                            activePlant.youtube!.trim().isNotEmpty) ...[
                          const SizedBox(height: 22),
                          DetailTanamanYoutube(
                            youtubeUrl: activePlant.youtube!,
                            plantName: activePlant.name,
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 3. Floating Circular Back Button di Atas Hero Image (Kiri Atas)
                  Positioned(
                    top: topPadding + 12,
                    left: 16,
                    child: DetailTanamanBackButton(onBack: _handleBack),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

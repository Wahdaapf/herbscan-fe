import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/features/artikel/models/article_item.dart';
import 'package:herbscan/features/artikel/providers/article_provider.dart';
import 'package:herbscan/features/bookmark/providers/bookmark_provider.dart';
import 'package:herbscan/features/dashboard/models/dashboard_data.dart';
import 'package:herbscan/features/dashboard/providers/dashboard_provider.dart';
import 'package:herbscan/features/history/models/history_item.dart';
import 'package:herbscan/features/history/providers/history_provider.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';
import 'package:herbscan/features/katalog/providers/katalog_provider.dart';
import 'package:herbscan/shared/components/cards/app_cards.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/icons/app_scan_icon.dart';
import 'package:herbscan/shared/components/navigation/app_bottom_bar.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';

class DashboardPage extends ConsumerStatefulWidget {
  final bool showBottomBar;

  const DashboardPage({
    super.key,
    this.showBottomBar = true,
  });

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  String _selectedCategory = 'Semua';

  final List<String> _categories = [
    'Semua',
    'Imunitas',
    'Diabetes',
    'Kolesterol',
  ];

  void _toggleHerbBookmark(HerbItem item) {
    ref.read(bookmarkProvider.notifier).toggleHerbBookmark(item);
  }

  void _toggleArticleBookmark(ArticleItem item) {
    ref.read(bookmarkProvider.notifier).toggleArticleBookmark(item);
  }

  /// Muat ulang seluruh data beranda, termasuk sinkronisasi riwayat server.
  Future<void> _refreshDashboard() async {
    ref.invalidate(dashboardProvider);
    ref.invalidate(popularPlantsProvider);
    ref.invalidate(articlesProvider);
    await ref.read(historyProvider.notifier).syncFromServer();
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(dashboardProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          // ===================================================================
          // WRAPPER 90% WIDTH:
          // Membatasi lebar seluruh elemen halaman dashboard menjadi 90% layar,
          // sedangkan semua komponen di dalamnya tetap mengisi width 100% wrapper.
          // ===================================================================
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.90,
            child: RefreshIndicator(
              color: AppColors.mainGreen,
              onRefresh: _refreshDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // 1. Header (Logo & Tagline)
                    _buildHeader(),
                    const SizedBox(height: 20),

                    // 2. Banner Scan Utama
                    _buildScanBanner(),
                    const SizedBox(height: 20),

                    // 3. Ringkasan aktivitas pengguna
                    _buildStatsSection(dashboard),
                    const SizedBox(height: 24),

                    // 4. Riwayat Pindai Terakhir
                    _buildRecentScansSection(dashboard),
                    const SizedBox(height: 24),

                    // 5. Daun Herbal Popular
                    _buildPopularHerbsSection(dashboard),
                    const SizedBox(height: 24),

                    // 6. Artikel Pilihan
                    _buildFeaturedArticlesSection(dashboard),

                    // Jarak bawah agar kartu terakhir saat di-scroll mentok tidak tertutup floating bottom bar
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomBar
          ? Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFFBFBFB).withValues(alpha: 0.0),
                            const Color(0xFFFBFBFB).withValues(alpha: 0.6),
                            const Color(0xFFFBFBFB).withValues(alpha: 0.9),
                            const Color(0xFFFBFBFB),
                          ],
                          stops: const [0.0, 0.3, 0.65, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 30, bottom: 16),
                  child: AppBottomBar(
                    currentIndex: 0,
                    onTap: (index) {
                      if (index == 1) {
                        context.go('/katalog');
                      } else if (index == 2) {
                        context.go('/artikel');
                      } else if (index == 3) {
                        context.go('/bookmark');
                      }
                    },
                    onScanTap: () {
                      context.push('/scan');
                    },
                  ),
                ),
              ],
            )
          : null,
    );
  }

  // ===========================================================================
  // 1. Header
  // ===========================================================================
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // App Logo centered
        Center(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Herb',
                  style: AppTypography.plusJakartaSans(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.mainGreen,
                  ),
                ),
                TextSpan(
                  text: 'Scan',
                  style: AppTypography.plusJakartaSans(
                    fontSize: 21,
                    fontWeight: FontWeight.w500,
                    color: AppColors.midGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Temukan Khasiat Daun Herbal',
          style: AppTypography.h2.copyWith(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Identifikasi nama dan khasiat alami tanaman di sekitarmu',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.subtitleText,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 2. Banner Scan Utama
  // ===========================================================================
  Widget _buildScanBanner() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF0F5A31),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F5A31).withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Pattern Asset Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/pattern.jpg',
              fit: BoxFit.cover,
              opacity: const AlwaysStoppedAnimation(0.7),
              alignment: Alignment.centerRight,
            ),
          ),

          // Gradient Overlay to ensure text readability on the left while revealing artwork on the right
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF0E562F).withValues(alpha: 0.98),
                    const Color(0xFF0E562F).withValues(alpha: 0.90),
                    const Color(0xFF0E562F).withValues(alpha: 0.45),
                    const Color(0xFF093E20).withValues(alpha: 0.15),
                  ],
                  stops: const [0.0, 0.45, 0.72, 1.0],
                ),
              ),
            ),
          ),

          // Banner Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan Daun Herbal',
                      style: AppTypography.h2.copyWith(
                        fontSize: 20.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      'Secara Instan',
                      style: AppTypography.h2.copyWith(
                        fontSize: 20.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Arahkan kamera ke daun herbal untuk\nhasil analisa AI akurasi tinggi dalam\nhitungan detik.',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.5,
                    color: AppColors.bannerSubtitle,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 30),
                InkWell(
                  onTap: () {
                    context.push('/scan');
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bannerButton,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppScanIcon(
                          size: 18,
                          color: AppColors.bannerButtonText,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Scan Sekarang',
                          style: AppTypography.button.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.bannerButtonText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. Ringkasan Aktivitas
  // ===========================================================================
  Widget _buildStatsSection(DashboardData? dashboard) {
    final history = ref.watch(historyProvider);
    final bookmarks = ref.watch(bookmarkProvider);
    final catalog = ref.watch(katalogProvider).plants.value;

    final summary = dashboard?.summary;
    final today = DateTime.now();
    final localToday = history.where((item) {
      final ts = item.timestamp.toLocal();
      return ts.year == today.year &&
          ts.month == today.month &&
          ts.day == today.day;
    }).length;

    final stats = <_DashboardStat>[
      _DashboardStat(
        label: 'Total Pindai',
        value: '${summary?.totalScans ?? history.length}',
        icon: Icons.document_scanner_rounded,
        color: AppColors.mainGreen,
      ),
      _DashboardStat(
        label: 'Pindai Hari Ini',
        value: '${summary?.scansToday ?? localToday}',
        icon: Icons.today_rounded,
        color: const Color(0xFF2F7FD8),
      ),
      _DashboardStat(
        label: 'Tanaman Herbal',
        value:
            '${summary?.herbalPlantsTotal ?? catalog?.where((h) => h.isHerbal).length ?? 0}',
        icon: Icons.eco_rounded,
        color: const Color(0xFFD27A2F),
      ),
      _DashboardStat(
        label: 'Disimpan',
        value:
            '${bookmarks.bookmarkedHerbs.length + bookmarks.bookmarkedArticles.length}',
        icon: Icons.bookmark_rounded,
        color: const Color(0xFF7A5AD8),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ringkasan Aktivitas',
              style: AppTypography.h3.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (dashboard != null)
              Text(
                'Diperbarui otomatis',
                style: AppTypography.caption.copyWith(
                  color: AppColors.mutedText,
                  fontSize: 11,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                _buildStatCard(stats[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(_DashboardStat stat) {
    return Container(
      width: 132,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDE7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainGreen.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: stat.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(stat.icon, size: 19, color: stat.color),
          ),
          const SizedBox(height: 12),
          Text(
            stat.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.titleText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 11.5,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. Riwayat Pindai Terakhir (Maksimal 2 item sesuai Visual Mockup Gambar 2)
  // ===========================================================================
  Widget _buildRecentScansSection(DashboardData? dashboard) {
    final historyList = ref.watch(historyProvider);
    // Riwayat lokal diprioritaskan karena menyimpan path foto asli perangkat.
    // Jika lokal masih kosong, pakai data terbaru dari endpoint agregat.
    final source = historyList.isNotEmpty
        ? historyList
        : (dashboard?.recentScans ?? const <HistoryItem>[]);
    final recentScans = source.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris Header: "Riwayat Pindai Terakhir" & "Lihat Semuanya ↗"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Riwayat Pindai Terakhir',
              style: AppTypography.h3.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            InkWell(
              onTap: () {
                context.push('/history');
              },
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Semuanya',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.arrow_outward_rounded,
                      size: 14,
                      color: AppColors.mutedText,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Daftar Kartu Riwayat (Hanya 2 item teratas)
        if (recentScans.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFECEFF2)),
            ),
            child: Center(
              child: Text(
                'Belum ada riwayat pindai. Ketuk tombol Scan untuk memulai.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
            ),
          )
        else
          ...List.generate(recentScans.length, (index) {
            final item = recentScans[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < recentScans.length - 1 ? 10 : 0,
              ),
              child: AppCard.type5(
                title: item.plantName,
                subtitle: item.latinName,
                accuracy: item.accuracy,
                imageUrl: item.imageUrl,
                imagePath: item.imagePath,
                onTap: () => _showScanDetailModal(item),
              ),
            );
          }),
      ],
    );
  }

  /// Modal detail hasil pindai saat kartu riwayat di beranda diketuk
  void _showScanDetailModal(HistoryItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (item.imagePath != null && item.imagePath!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: double.infinity,
                    height: 180,
                    child: Image.file(
                      File(item.imagePath!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          item.imageUrl != null
                              ? Image.network(item.imageUrl!, fit: BoxFit.cover)
                              : const SizedBox.shrink(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ] else if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: double.infinity,
                    height: 180,
                    child: Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.mainGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.eco_rounded,
                        color: AppColors.mainGreen,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.plantName,
                          style: AppTypography.h3.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          item.latinName,
                          style: AppTypography.bodySmall.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'Akurasi ${item.accuracy}',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accuracyGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (item.benefits.isNotEmpty) ...[
                Text(
                  'Khasiat Alami:',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: item.benefits.map((b) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F6F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD6E6D8)),
                      ),
                      child: Text(
                        b,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.mainGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: const BorderSide(color: Color(0xFFD0D7D1)),
                      ),
                      child: Text(
                        'Tutup',
                        style: AppTypography.button.copyWith(
                          color: AppColors.bodyText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push('/history');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Lihat Riwayat',
                        style: AppTypography.button.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // 5. Daun Herbal Popular
  // ===========================================================================
  Widget _buildPopularHerbsSection(DashboardData? dashboard) {
    // Data utama dari endpoint agregat; bila kosong/gagal, fallback ke
    // GET /api/plants/popular lalu katalog seperti sebelumnya.
    final plantsAsync = ref.watch(popularPlantsProvider);
    final dashboardPlants = dashboard?.popularPlants ?? const <HerbItem>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daun Herbal Popular',
          style: AppTypography.h3.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Paling sering dipindai pengguna',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: 12),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _categories.map((category) {
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () {
                    setState(() => _selectedCategory = category);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.chipActiveBg
                          : AppColors.chipInactiveBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.chipInactiveBorder,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      category,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : AppColors.chipInactiveText,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        // Popular Cards dari backend (GET /api/plants)
        _buildPopularHerbsContent(plantsAsync, dashboardPlants),
      ],
    );
  }

  Widget _buildPopularHerbsContent(
    AsyncValue<List<HerbItem>> plantsAsync,
    List<HerbItem> dashboardPlants,
  ) {
    final hasDashboardPlants = dashboardPlants.any((h) => h.isHerbal);
    final isLoading = !hasDashboardPlants &&
        plantsAsync.isLoading &&
        !plantsAsync.hasValue;
    if (isLoading) {
      return Row(
        children: [
          for (var i = 0; i < 2; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            const Expanded(
              child: AspectRatio(
                aspectRatio: 0.72,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFF1F5F1),
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    if (!hasDashboardPlants && plantsAsync.hasError && !plantsAsync.hasValue) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFECEFF2)),
        ),
        child: Column(
          children: [
            Text(
              'Gagal memuat daun herbal populer.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.invalidate(popularPlantsProvider),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final allHerbs = hasDashboardPlants
        ? dashboardPlants.where((h) => h.isHerbal).toList()
        : plantsAsync.maybeWhen(
            data: (items) => items.where((h) => h.isHerbal).toList(),
            orElse: () => <HerbItem>[],
          );
    bool matchesCategory(HerbItem herb) =>
        _selectedCategory == 'Semua' ||
        herb.categories.contains(_selectedCategory);

    final popular = allHerbs.where(matchesCategory).take(2).toList();

    // Fallback katalog: daftar populer bisa terbatas, jadi kategori tertentu
    // (mis. "Hipertensi") bisa kosong walau katalog menyimpan datanya.
    // Ambil dari katalog agar filter kategori tidak menampilkan state kosong.
    if (popular.isEmpty) {
      final catalogItems = ref.watch(katalogProvider).plants.maybeWhen(
            data: (items) => items.where((h) => h.isHerbal).toList(),
            orElse: () => <HerbItem>[],
          );
      final seenIds = allHerbs.map((h) => h.id).toSet();
      popular.addAll(
        catalogItems
            .where((h) => matchesCategory(h) && !seenIds.contains(h.id))
            .take(2),
      );
    }

    if (popular.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFECEFF2)),
        ),
        child: Center(
          child: Text(
            'Belum ada daun herbal untuk kategori ini.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.mutedText,
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < popular.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(child: _buildPopularHerbCard(popular[i])),
        ],
        if (popular.length == 1) const Spacer(),
      ],
    );
  }

  Widget _buildPopularHerbCard(HerbItem herb) {
    return AppCard.type1(
      title: herb.name,
      subtitle: herb.latinName,
      imageUrl: herb.imageUrl,
      tags: [
        if (herb.scanCount > 0) '${herb.scanCount} dipindai',
        ...herb.tags,
      ],
      isBookmarked:
          ref.watch(bookmarkProvider).isHerbBookmarked(herb.id),
      onBookmarkTap: () => _toggleHerbBookmark(herb),
      onTap: () {
        context.push('/katalog/detail/${herb.classId}', extra: herb);
      },
    );
  }

  // ===========================================================================
  // 6. Artikel Pilihan
  // ===========================================================================
  Widget _buildFeaturedArticlesSection(DashboardData? dashboard) {
    final articlesAsync = ref.watch(articlesProvider);
    final dashboardArticles =
        dashboard?.articleHighlights ?? const <ArticleItem>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Artikel Pilihan',
          style: AppTypography.h3.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        if (dashboardArticles.isNotEmpty)
          _buildArticleCards(dashboardArticles)
        else
          articlesAsync.when(
            loading: () => Column(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ],
              ],
            ),
            error: (error, stackTrace) => Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFECEFF2)),
              ),
              child: Column(
                children: [
                  Text(
                    'Gagal memuat artikel.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => ref.invalidate(articlesProvider),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
            data: (articles) {
              if (articles.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFECEFF2)),
                  ),
                  child: Center(
                    child: Text(
                      'Belum ada artikel.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ),
                );
              }
              return _buildArticleCards(articles);
            },
          ),
      ],
    );
  }

  Widget _buildArticleCards(List<ArticleItem> articles) {
    final featured = articles.firstWhere(
      (article) => article.isFeatured,
      orElse: () => articles.first,
    );
    final rest = articles
        .where((article) => article.id != featured.id)
        .take(1)
        .toList();
    final shown = [featured, ...rest];
    final bookmarks = ref.watch(bookmarkProvider);

    return Column(
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          AppCard.type4(
            category: shown[i].category,
            timeAgo: shown[i].timeAgo,
            title: shown[i].title,
            authorName: shown[i].authorName,
            imageUrl: shown[i].imageUrl,
            isBookmarked: bookmarks.isArticleBookmarked(shown[i].id),
            onBookmarkTap: () => _toggleArticleBookmark(shown[i]),
            onTap: () {
              context.push(
                '/artikel/detail',
                extra: shown[i],
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Model kecil untuk kartu statistik beranda.
class _DashboardStat {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _DashboardStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

/// Botanical Pattern Painter for the Scan Banner Background
/// Reproduces the delicate line-art herbal leaf illustration & berries watermark
class BotanicalPatternPainter extends CustomPainter {
  const BotanicalPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle translucent light green / mint stroke for the botanical line art
    final strokePaint = Paint()
      ..color = const Color(0xFF8CE3A0).withValues(alpha: 0.17)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final veinPaint = Paint()
      ..color = const Color(0xFF8CE3A0).withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    // Helper: Draw an individual herbal leaf with central vein & delicate side veins
    void drawLeaf({
      required double x,
      required double y,
      required double length,
      required double width,
      required double angleDeg,
    }) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angleDeg * 3.1415926535 / 180.0);

      final leafPath = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.35, -width * 0.58, length, 0)
        ..quadraticBezierTo(length * 0.35, width * 0.58, 0, 0);

      canvas.drawPath(leafPath, strokePaint);

      // Central main vein
      final mainVein = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.45, 0, length * 0.9, 0);
      canvas.drawPath(mainVein, veinPaint);

      // Delicate lateral side veins
      for (final t in [0.25, 0.48, 0.68]) {
        final vLen = width * 0.40 * (1.0 - (t - 0.48).abs());
        final v1 = Path()
          ..moveTo(length * t, 0)
          ..quadraticBezierTo(
            length * (t + 0.08),
            -vLen * 0.5,
            length * (t + 0.14),
            -vLen,
          );
        final v2 = Path()
          ..moveTo(length * t, 0)
          ..quadraticBezierTo(
            length * (t + 0.08),
            vLen * 0.5,
            length * (t + 0.14),
            vLen,
          );
        canvas.drawPath(v1, veinPaint);
        canvas.drawPath(v2, veinPaint);
      }

      canvas.restore();
    }

    // Helper: Draw an oval berry with stem
    void drawBerry({
      required double x,
      required double y,
      required double rx,
      required double ry,
      required double angleDeg,
      required double stemStartX,
      required double stemStartY,
    }) {
      // Pedicel / stem
      final stemPath = Path()
        ..moveTo(stemStartX, stemStartY)
        ..quadraticBezierTo(
          (stemStartX + x) / 2,
          (stemStartY + y) / 2,
          x,
          y,
        );
      canvas.drawPath(stemPath, strokePaint);

      // Berry oval shape
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angleDeg * 3.1415926535 / 180.0);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        strokePaint,
      );
      canvas.restore();
    }

    final w = size.width;
    final h = size.height;

    // --- 1. Branch 1: Main upright branch curving upwards on far right ---
    final stem1 = Path()
      ..moveTo(w - 22, h + 15)
      ..cubicTo(w - 28, h * 0.72, w - 12, h * 0.36, w - 26, -15);
    canvas.drawPath(stem1, strokePaint);

    drawLeaf(x: w - 25, y: h * 0.82, length: 30, width: 14, angleDeg: -45);
    drawLeaf(x: w - 23, y: h * 0.80, length: 28, width: 13, angleDeg: 35);
    drawLeaf(x: w - 20, y: h * 0.60, length: 34, width: 15, angleDeg: -55);
    drawLeaf(x: w - 18, y: h * 0.58, length: 30, width: 14, angleDeg: 25);
    drawLeaf(x: w - 14, y: h * 0.38, length: 36, width: 16, angleDeg: -65);
    drawLeaf(x: w - 15, y: h * 0.34, length: 32, width: 14, angleDeg: 15);
    drawLeaf(x: w - 22, y: h * 0.16, length: 30, width: 13, angleDeg: -75);
    drawLeaf(x: w - 24, y: h * 0.12, length: 26, width: 12, angleDeg: 8);
    drawLeaf(x: w - 26, y: -2, length: 24, width: 11, angleDeg: -85);

    // --- 2. Branch 2: Second leafy sprig curving towards center-right ---
    final stem2 = Path()
      ..moveTo(w - 78, h + 15)
      ..cubicTo(w - 82, h * 0.65, w - 66, h * 0.35, w - 92, h * 0.05);
    canvas.drawPath(stem2, strokePaint);

    drawLeaf(x: w - 80, y: h * 0.75, length: 30, width: 13, angleDeg: -130);
    drawLeaf(x: w - 78, y: h * 0.72, length: 26, width: 12, angleDeg: -40);
    drawLeaf(x: w - 74, y: h * 0.52, length: 32, width: 14, angleDeg: -135);
    drawLeaf(x: w - 72, y: h * 0.48, length: 28, width: 13, angleDeg: -35);
    drawLeaf(x: w - 70, y: h * 0.30, length: 30, width: 13, angleDeg: -125);
    drawLeaf(x: w - 73, y: h * 0.26, length: 26, width: 12, angleDeg: -25);
    drawLeaf(x: w - 88, y: h * 0.12, length: 24, width: 11, angleDeg: -110);

    // --- 3. Branch 3: Lower right cluster of 3 distinct berries (File 2) ---
    final berryStemOriginX = w - 46;
    final berryStemOriginY = h * 0.70;
    drawBerry(
      x: w - 40,
      y: h * 0.83,
      rx: 6.5,
      ry: 10.5,
      angleDeg: -22,
      stemStartX: berryStemOriginX,
      stemStartY: berryStemOriginY,
    );
    drawBerry(
      x: w - 24,
      y: h * 0.89,
      rx: 7.5,
      ry: 11.5,
      angleDeg: 10,
      stemStartX: berryStemOriginX + 6,
      stemStartY: berryStemOriginY + 12,
    );
    drawBerry(
      x: w - 50,
      y: h * 0.94,
      rx: 6.5,
      ry: 9.5,
      angleDeg: -38,
      stemStartX: berryStemOriginX,
      stemStartY: berryStemOriginY + 10,
    );

    // --- 4. Delicate leaf accents floating towards the center ---
    drawLeaf(x: w - 124, y: h * 0.46, length: 27, width: 12, angleDeg: -58);
    drawLeaf(x: w - 138, y: h * 0.28, length: 24, width: 10, angleDeg: -42);
    drawLeaf(x: w - 108, y: h * 0.76, length: 28, width: 12, angleDeg: -140);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


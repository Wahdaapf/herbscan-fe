import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/components/cards/app_cards.dart';
import '../../../shared/components/colors/app_colors.dart';
import '../../../shared/components/navigation/app_bottom_bar.dart';
import '../../../shared/components/typography/app_typography.dart';
import '../models/history_item.dart';
import '../providers/history_provider.dart';

/// Halaman Riwayat Pindai Terakhir (Sesuai Visual Mockup Gambar 1)
/// Menampilkan daftar seluruh daun herbal yang telah dipindai lengkap dengan
/// foto hasil kamera/galeri, nama tanaman, nama latin, persentase akurasi, dan tanggal.
class HistoryPage extends ConsumerWidget {
  final bool showBottomBar;

  const HistoryPage({
    super.key,
    this.showBottomBar = true,
  });

  void _showDetailBottomSheet(
    BuildContext context,
    WidgetRef ref,
    HistoryItem item,
  ) {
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
              // Handle Drag Indicator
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

              // 1. Foto Hasil Pindai
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  height: 190,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildDetailImage(item),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 60,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.65),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.60),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                color: Color(0xFF6EE7B7),
                                size: 12,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                item.date,
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 2. Info Nama Tanaman & Akurasi
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.mainGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.eco_rounded,
                        color: AppColors.mainGreen,
                        size: 28,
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
                          style: AppTypography.h2.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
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

              // 3. Khasiat & Karakteristik
              if (item.benefits.isNotEmpty) ...[
                Text(
                  'Khasiat & Karakteristik:',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleText,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: item.benefits.map((b) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F6F2),
                        borderRadius: BorderRadius.circular(14),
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

              // 4. Tombol Aksi
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    final confirmed = await _confirmDelete(
                      ctx,
                      'Riwayat scan "${item.plantName}" akan dihapus permanen.',
                    );
                    if (!confirmed) return;
                    if (ctx.mounted) Navigator.pop(ctx);
                    await ref
                        .read(historyProvider.notifier)
                        .removeHistoryItem(item.id);
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFB91C1C),
                    size: 20,
                  ),
                  label: Text(
                    'Hapus Riwayat Ini',
                    style: AppTypography.button.copyWith(
                      color: const Color(0xFFB91C1C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.go('/katalog');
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
                        'Lihat di Katalog',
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

  Widget _buildDetailImage(HistoryItem item) {
    if (item.imagePath != null && item.imagePath!.isNotEmpty) {
      final file = File(item.imagePath!);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    if (item.imageUrl != null && item.imageUrl!.isNotEmpty) {
      return Image.network(
        item.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
      );
    }
    return _buildPlaceholderImage();
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: const Color(0xFFE8ECE7),
      child: const Center(
        child: Icon(
          Icons.eco_rounded,
          color: AppColors.mainGreen,
          size: 48,
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Riwayat?'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Color(0xFFB91C1C)),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyList = ref.watch(historyProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: screenWidth * 0.90,
            child: Column(
              children: [
                const SizedBox(height: 16),

                // =============================================================
                // Header: "Riwayat Pindai Terakhir" (Presisi seperti Gambar 1)
                // =============================================================
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (context.canPop())
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.titleText,
                            size: 24,
                          ),
                          splashRadius: 22,
                        ),
                      ),
                    Center(
                      child: Text(
                        'Riwayat Pindai Terakhir',
                        textAlign: TextAlign.center,
                        style: AppTypography.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    if (historyList.isNotEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          tooltip: 'Hapus semua riwayat',
                          onPressed: () async {
                            final confirmed = await _confirmDelete(
                              context,
                              'Seluruh riwayat scan akan dihapus permanen.',
                            );
                            if (!confirmed) return;
                            await ref
                                .read(historyProvider.notifier)
                                .clearHistory();
                          },
                          icon: const Icon(
                            Icons.delete_sweep_outlined,
                            color: AppColors.bodyText,
                            size: 24,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // =============================================================
                // Daftar Riwayat Pindai (Card Type 6)
                // =============================================================
                Expanded(
                  child: historyList.isEmpty
                      ? _buildEmptyState(context)
                      : RefreshIndicator(
                          onRefresh: () => ref
                              .read(historyProvider.notifier)
                              .syncFromServer(),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            itemCount: historyList.length + 1, // +1 untuk spacer bawah
                            separatorBuilder: (context, index) {
                              if (index == historyList.length - 1) {
                                return const SizedBox.shrink();
                              }
                              return const SizedBox(height: 12);
                            },
                            itemBuilder: (context, index) {
                              // Spacer terbawah agar kartu paling akhir tidak tertutup floating bottom bar
                              if (index == historyList.length) {
                                return const SizedBox(height: 120);
                              }

                              final item = historyList[index];
                              return Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 24),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                                confirmDismiss: (_) => _confirmDelete(
                                  context,
                                  'Riwayat scan "${item.plantName}" akan dihapus permanen.',
                                ),
                                onDismissed: (_) => ref
                                    .read(historyProvider.notifier)
                                    .removeHistoryItem(item.id),
                                child: AppCard.type6(
                                  title: item.plantName,
                                  subtitle: item.latinName,
                                  accuracy: item.accuracy,
                                  date: item.date,
                                  imagePath: item.imagePath,
                                  imageUrl: item.imageUrl,
                                  onTap: () => _showDetailBottomSheet(
                                    context,
                                    ref,
                                    item,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: showBottomBar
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
                      if (index == 0) {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/dashboard');
                        }
                      } else if (index == 1) {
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.mainGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.history_rounded,
                size: 38,
                color: AppColors.mainGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum Ada Riwayat Pindai',
            style: AppTypography.h3.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.titleText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Daun herbal yang berhasil Anda pindai\nakan tersimpan otomatis di sini.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.mutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.push('/scan'),
            icon: const Icon(Icons.camera_alt_rounded, size: 18),
            label: const Text('Scan Daun Sekarang'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

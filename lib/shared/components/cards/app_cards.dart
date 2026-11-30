import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../colors/app_colors.dart';
import '../typography/app_typography.dart';

// =============================================================================
// APP CARDS - Kumpulan Komponen Card Reusable (Tipe 1 - 6)
// =============================================================================

/// Kelas pembungkus untuk mempermudah pemanggilan kartu berdasarkan tipenya:
/// - [AppCard.type1] : Kartu Tanaman Vertikal (Grid)
/// - [AppCard.type2] : Kartu Artikel Vertikal Besar
/// - [AppCard.type3] : Kartu Tanaman Horizontal
/// - [AppCard.type4] : Kartu Artikel Horizontal
/// - [AppCard.type5] : Kartu Riwayat Pindai (Scan History / Akurasi Ringkas)
/// - [AppCard.type6] : Kartu Riwayat Pindai Lengkap (Foto, Nama, Akurasi, Tanggal)
class AppCard {
  static Widget type1({
    Key? key,
    required String title,
    String? subtitle,
    required String imageUrl,
    List<String> tags = const [],
    bool isBookmarked = false,
    VoidCallback? onBookmarkTap,
    VoidCallback? onTap,
  }) {
    return AppCard1(
      key: key,
      title: title,
      subtitle: subtitle,
      imageUrl: imageUrl,
      tags: tags,
      isBookmarked: isBookmarked,
      onBookmarkTap: onBookmarkTap,
      onTap: onTap,
    );
  }

  static Widget type2({
    Key? key,
    required String title,
    required String description,
    required String imageUrl,
    required String authorName,
    String? authorAvatarUrl,
    String authorInitials = 'DH',
    String timeAgo = '8 Menit Lalu',
    bool isBookmarked = false,
    VoidCallback? onBookmarkTap,
    VoidCallback? onTap,
  }) {
    return AppCard2(
      key: key,
      title: title,
      description: description,
      imageUrl: imageUrl,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      authorInitials: authorInitials,
      timeAgo: timeAgo,
      isBookmarked: isBookmarked,
      onBookmarkTap: onBookmarkTap,
      onTap: onTap,
    );
  }

  static Widget type3({
    Key? key,
    required String title,
    String? subtitle,
    required String imageUrl,
    List<String> tags = const [],
    bool isBookmarked = true,
    VoidCallback? onBookmarkTap,
    VoidCallback? onTap,
    VoidCallback? onArrowTap,
  }) {
    return AppCard3(
      key: key,
      title: title,
      subtitle: subtitle,
      imageUrl: imageUrl,
      tags: tags,
      isBookmarked: isBookmarked,
      onBookmarkTap: onBookmarkTap,
      onTap: onTap,
      onArrowTap: onArrowTap,
    );
  }

  static Widget type4({
    Key? key,
    required String title,
    required String category,
    required String authorName,
    required String imageUrl,
    String timeAgo = '8 Menit Lalu',
    bool isBookmarked = false,
    VoidCallback? onBookmarkTap,
    VoidCallback? onTap,
    Color? categoryBgColor,
    Color? categoryTextColor,
  }) {
    return AppCard4(
      key: key,
      title: title,
      category: category,
      authorName: authorName,
      imageUrl: imageUrl,
      timeAgo: timeAgo,
      isBookmarked: isBookmarked,
      onBookmarkTap: onBookmarkTap,
      onTap: onTap,
      categoryBgColor: categoryBgColor,
      categoryTextColor: categoryTextColor,
    );
  }

  static Widget type5({
    Key? key,
    required String title,
    required String subtitle,
    required String accuracy,
    String accuracyLabel = 'Tingkat Akurasi',
    String? imageUrl,
    String? imagePath,
    Uint8List? imageBytes,
    IconData icon = Icons.eco_rounded,
    Color iconBackgroundColor = const Color(0xFF0C4F2B),
    VoidCallback? onTap,
  }) {
    return AppCard5(
      key: key,
      title: title,
      subtitle: subtitle,
      accuracy: accuracy,
      accuracyLabel: accuracyLabel,
      imageUrl: imageUrl,
      imagePath: imagePath,
      imageBytes: imageBytes,
      icon: icon,
      iconBackgroundColor: iconBackgroundColor,
      onTap: onTap,
    );
  }

  static Widget type6({
    Key? key,
    required String title,
    required String subtitle,
    required String accuracy,
    required String date,
    String? imageUrl,
    String? imagePath,
    Uint8List? imageBytes,
    String accuracyLabel = 'Tingkat Akurasi',
    VoidCallback? onTap,
  }) {
    return AppCard6(
      key: key,
      title: title,
      subtitle: subtitle,
      accuracy: accuracy,
      date: date,
      imageUrl: imageUrl,
      imagePath: imagePath,
      imageBytes: imageBytes,
      accuracyLabel: accuracyLabel,
      onTap: onTap,
    );
  }
}

// =============================================================================
// TIPE 1: Kartu Tanaman Vertikal (Grid Katalog)
// =============================================================================

/// [AppCard1]: Kartu tanaman herbal vertikal untuk tampilan grid 2 kolom.
class AppCard1 extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String imageUrl;
  final List<String> tags;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onTap;

  const AppCard1({
    super.key,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.tags = const [],
    this.isBookmarked = false,
    this.onBookmarkTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFECEFF2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar dengan Tombol Bookmark
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(17),
                    ),
                    child: SizedBox(
                      height: 118,
                      width: double.infinity,
                      child: _buildNetworkImage(imageUrl),
                    ),
                  ),

                  // Tombol Bookmark bundar putih
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _buildCircularBookmarkButton(
                      isBookmarked: isBookmarked,
                      onTap: onBookmarkTap,
                    ),
                  ),
                ],
              ),

              // Detail Teks & Tags
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: AppColors.black,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.plusJakartaSans(
                          fontStyle: FontStyle.italic,
                          fontSize: 10.5,
                          color: AppColors.bodyText.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: tags.map((tag) => _buildTagPill(tag)).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Backward compatibility
typedef Card1 = AppCard1;

// =============================================================================
// TIPE 2: Kartu Artikel Vertikal Besar (Foto atas, deskripsi, dokter di bawah)
// =============================================================================

/// [AppCard2]: Kartu artikel vertikal ukuran penuh dengan gambar atas,
/// judul artikel ilmiah, kutipan ringkasan, dan author dokter di bawah.
class AppCard2 extends StatelessWidget {
  final String title;
  final String description;
  final String imageUrl;
  final String authorName;
  final String? authorAvatarUrl;
  final String authorInitials;
  final String timeAgo;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onTap;

  const AppCard2({
    super.key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.authorName,
    this.authorAvatarUrl,
    this.authorInitials = 'DH',
    this.timeAgo = '8 Menit Lalu',
    this.isBookmarked = false,
    this.onBookmarkTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFECEFF2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar dengan Tombol Bookmark
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(17),
                    ),
                    child: SizedBox(
                      height: 155,
                      width: double.infinity,
                      child: _buildNetworkImage(imageUrl),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _buildCircularBookmarkButton(
                      isBookmarked: isBookmarked,
                      onTap: onBookmarkTap,
                    ),
                  ),
                ],
              ),

              // Konten Artikel & Author
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        color: AppColors.black,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 11.5,
                        color: const Color(0xFF64748B),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Author Dokter & Waktu
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 17,
                          backgroundColor: const Color(0xFF5C9348),
                          backgroundImage: authorAvatarUrl != null
                              ? NetworkImage(authorAvatarUrl!)
                              : null,
                          child: authorAvatarUrl == null
                              ? Text(
                                  authorInitials,
                                  style: AppTypography.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11.5,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                authorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.plusJakartaSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: AppColors.black,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF64748B),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    timeAgo,
                                    style: AppTypography.plusJakartaSans(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 11,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TIPE 3: Kartu Tanaman Horizontal (Foto kiri, tags tengah, panah & bookmark kanan)
// =============================================================================

/// [AppCard3]: Kartu tanaman bentuk horizontal memanjang.
/// Foto kotak di sisi kiri, nama & tags di tengah, serta bookmark dan tombol panah di sisi kanan.
class AppCard3 extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String imageUrl;
  final List<String> tags;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onTap;
  final VoidCallback? onArrowTap;

  const AppCard3({
    super.key,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.tags = const [],
    this.isBookmarked = true,
    this.onBookmarkTap,
    this.onTap,
    this.onArrowTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFECEFF2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Gambar kotak kiri
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 82,
                  height: 82,
                  child: _buildNetworkImage(imageUrl),
                ),
              ),
              const SizedBox(width: 12),

              // Detail Teks & Tags
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.black,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.plusJakartaSans(
                          fontStyle: FontStyle.italic,
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    if (tags.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: tags.map((tag) => _buildTagPill(tag)).toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Sisi Kanan: Bookmark atas & Tombol Panah bawah
              SizedBox(
                height: 82,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onBookmarkTap,
                        child: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBookmarked
                              ? AppColors.mainGreen
                              : const Color(0xFF64748B),
                          size: 24,
                        ),
                      ),
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onArrowTap ?? onTap,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TIPE 4: Kartu Artikel Horizontal (Foto kiri, kategori "Tips Dokter", dokter)
// =============================================================================

/// [AppCard4]: Kartu artikel bentuk horizontal.
/// Foto di sebelah kiri, badge kategori "Tips Dokter" & waktu di atas,
/// judul artikel di tengah, dan nama dokter di bawah.
class AppCard4 extends StatelessWidget {
  final String title;
  final String category;
  final String authorName;
  final String imageUrl;
  final String timeAgo;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onTap;
  final Color? categoryBgColor;
  final Color? categoryTextColor;

  const AppCard4({
    super.key,
    required this.title,
    required this.category,
    required this.authorName,
    required this.imageUrl,
    this.timeAgo = '8 Menit Lalu',
    this.isBookmarked = false,
    this.onBookmarkTap,
    this.onTap,
    this.categoryBgColor,
    this.categoryTextColor,
  });

  Color _resolveCategoryBg() {
    if (categoryBgColor != null) return categoryBgColor!;
    final cat = category.toLowerCase();
    if (cat.contains('klinis')) return AppColors.tagClinicalBg;
    if (cat.contains('dokter')) return AppColors.tagDoctorBg;
    return AppColors.accentGreen;
  }

  Color _resolveCategoryText() {
    if (categoryTextColor != null) return categoryTextColor!;
    final cat = category.toLowerCase();
    if (cat.contains('klinis')) return AppColors.tagClinicalText;
    if (cat.contains('dokter')) return AppColors.tagDoctorText;
    return AppColors.mainGreenHover;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFECEFF2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar kotak kiri
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: _buildNetworkImage(imageUrl),
                ),
              ),
              const SizedBox(width: 12),

              // Detail Artikel Kanan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Baris Kategori, Waktu, & Bookmark
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _resolveCategoryBg(),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                category,
                                style: AppTypography.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _resolveCategoryText(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Row(
                              children: [
                                Container(
                                  width: 3.5,
                                  height: 3.5,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF64748B),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  timeAgo,
                                  style: AppTypography.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onBookmarkTap,
                            child: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 19,
                              color: isBookmarked
                                  ? AppColors.mainGreen
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Judul Artikel
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.black,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Penulis Dokter
                    Text(
                      authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TIPE 5: Kartu Riwayat Pindai (Scan History / Akurasi)
// =============================================================================

/// [AppCard5]: Kartu riwayat pemindaian dengan ikon daun, nama tanaman,
/// nama latin, serta persentase tingkat akurasi di sebelah kanan.
class AppCard5 extends StatelessWidget {
  final String title;
  final String subtitle;
  final String accuracy;
  final String accuracyLabel;
  final String? imageUrl;
  final String? imagePath;
  final Uint8List? imageBytes;
  final IconData icon;
  final Color iconBackgroundColor;
  final VoidCallback? onTap;

  const AppCard5({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accuracy,
    this.accuracyLabel = 'Tingkat Akurasi',
    this.imageUrl,
    this.imagePath,
    this.imageBytes,
    this.icon = Icons.eco_rounded,
    this.iconBackgroundColor = const Color(0xFF0C4F2B),
    this.onTap,
  });

  Widget _buildLeadingThumbnail() {
    if (imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Image.memory(
            imageBytes!,
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    if (imagePath != null && imagePath!.isNotEmpty) {
      final file = File(imagePath!);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Image.file(
              file,
              fit: BoxFit.cover,
            ),
          ),
        );
      }
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 44,
          height: 44,
          child: _buildNetworkImage(imageUrl!),
        ),
      );
    }
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: iconBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFECEFF2),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Gambar Hasil Scan atau Icon Fallback
              _buildLeadingThumbnail(),
              const SizedBox(width: 14),

              // Judul & Nama Latin
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.titleText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 11.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Info Tingkat Akurasi
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    accuracyLabel,
                    style: AppTypography.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.accuracyGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    accuracy,
                    style: AppTypography.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF094E27),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TIPE 6: Kartu Riwayat Pindai Penuh (Full Scan History Card dengan Thumbnail & Tanggal)
// =============================================================================

/// [AppCard6]: Kartu riwayat pemindaian lengkap (History Page).
/// Menampilkan foto jepretan kamera/galeri di sisi kiri, nama herbal & nama latin di tengah,
/// serta persentase akurasi dan tanggal pemindaian di sisi kanan.
class AppCard6 extends StatelessWidget {
  final String title;
  final String subtitle;
  final String accuracy;
  final String date;
  final String? imageUrl;
  final String? imagePath;
  final Uint8List? imageBytes;
  final String accuracyLabel;
  final VoidCallback? onTap;

  const AppCard6({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accuracy,
    required this.date,
    this.imageUrl,
    this.imagePath,
    this.imageBytes,
    this.accuracyLabel = 'Tingkat Akurasi',
    this.onTap,
  });

  Widget _buildThumbnail() {
    if (imageBytes != null) {
      return Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
      );
    }
    if (imagePath != null && imagePath!.isNotEmpty) {
      final file = File(imagePath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
        );
      }
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return _buildNetworkImage(imageUrl!);
    }
    return Container(
      color: AppColors.mainGreen.withValues(alpha: 0.12),
      child: const Center(
        child: Icon(
          Icons.eco_rounded,
          color: AppColors.mainGreen,
          size: 28,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFECEFF2),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Thumbnail Foto Daun Kotak dengan Sudut Rounded
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: _buildThumbnail(),
                ),
              ),
              const SizedBox(width: 14),

              // 2. Judul & Nama Latin Tanaman
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.titleText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 11.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // 3. Kolom Kanan: Tingkat Akurasi (atas) & Tanggal Pindai (bawah)
              SizedBox(
                height: 68,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          accuracyLabel,
                          style: AppTypography.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accuracyGreen,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          accuracy,
                          style: AppTypography.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF094E27),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      date,
                      style: AppTypography.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Helper Widgets Internal
// =============================================================================

Widget _buildNetworkImage(String url) {
  return Image.network(
    url,
    fit: BoxFit.cover,
    loadingBuilder: (context, child, loadingProgress) {
      if (loadingProgress == null) return child;
      return Container(
        color: const Color(0xFFF1F5F9),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.mainGreen,
            ),
          ),
        ),
      );
    },
    errorBuilder: (context, error, stackTrace) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.midGreen.withValues(alpha: 0.25),
              AppColors.accentGreen.withValues(alpha: 0.5),
            ],
          ),
        ),
        child: const Center(
          child: Icon(
            Icons.eco_rounded,
            size: 32,
            color: AppColors.mainGreen,
          ),
        ),
      );
    },
  );
}

Widget _buildCircularBookmarkButton({
  required bool isBookmarked,
  VoidCallback? onTap,
}) {
  return MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            size: 17,
            color: isBookmarked ? AppColors.mainGreen : AppColors.black,
          ),
        ),
      ),
    ),
  );
}

Widget _buildTagPill(String tag) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 6,
      vertical: 2.5,
    ),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF1F8),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      tag,
      style: AppTypography.plusJakartaSans(
        fontSize: 9,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF4A7298),
      ),
    ),
  );
}

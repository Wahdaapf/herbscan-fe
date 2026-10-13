import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../shared/components/colors/app_colors.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedNavIndex = 0;
  String _selectedCategory = 'Semua';

  final List<String> _categories = [
    'Semua',
    'Imunitas',
    'Diabetes',
    'Kolesterol',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // -- Scrollable Main Content ----------------------------------
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header (Logo & Tagline)
                  _buildHeader(),
                  const SizedBox(height: 20),

                  // 2. Banner Scan Utama
                  _buildScanBanner(),
                  const SizedBox(height: 24),

                  // 3. Riwayat Pindai Terakhir
                  _buildRecentScansSection(),
                  const SizedBox(height: 24),

                  // 4. Daun Herbal Popular
                  _buildPopularHerbsSection(),
                  const SizedBox(height: 24),

                  // 5. Artikel Pilihan
                  _buildFeaturedArticlesSection(),
                ],
              ),
            ),

            // -- Floating Bottom Navigation Bar ---------------------------
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: _buildBottomNavigationBar(),
            ),
          ],
        ),
      ),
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
                  style: GoogleFonts.inter(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.mainGreen,
                  ),
                ),
                TextSpan(
                  text: 'Scan',
                  style: GoogleFonts.inter(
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
          style: GoogleFonts.inter(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: AppColors.titleText,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Identifikasi nama dan khasiat alami tanaman di sekitarmu',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w400,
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
        gradient: const LinearGradient(
          colors: [AppColors.bannerGradientStart, AppColors.bannerGradientEnd],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.bannerGradientStart.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Botanical line-art leaf pattern watermark matching File 2
          const Positioned.fill(
            child: CustomPaint(
              painter: BotanicalPatternPainter(),
            ),
          ),

          // Banner Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan Daun Herbal',
                      style: GoogleFonts.inter(
                        fontSize: 20.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -0.2,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      'Secara Instan',
                      style: GoogleFonts.inter(
                        fontSize: 20.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Arahkan kamera ke daun herbal untuk\nhasil analisa AI akurasi tinggi dalam\nhitungan detik.',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.bannerSubtitle,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                InkWell(
                  onTap: () {
                    // Action tombol scan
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
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 18,
                          color: AppColors.bannerButtonText,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Scan Sekarang',
                          style: GoogleFonts.inter(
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
  // 3. Riwayat Pindai Terakhir
  // ===========================================================================
  Widget _buildRecentScansSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Riwayat Pindai Terakhir',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.titleText,
          ),
        ),
        const SizedBox(height: 12),
        _buildRecentScanItem(
          name: 'Daun Kemangi',
          latinName: 'Ocimum basilicum L.',
          accuracy: '90%',
        ),
        const SizedBox(height: 10),
        _buildRecentScanItem(
          name: 'Daun Kumis Kucing',
          latinName: 'Orthosiphon aristatus',
          accuracy: '96%',
        ),
      ],
    );
  }

  Widget _buildRecentScanItem({
    required String name,
    required String latinName,
    required String accuracy,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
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
          // Leaf Icon Box
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.bannerGradientStart,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.eco_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Titles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.inter(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  latinName,
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontStyle: FontStyle.italic,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),

          // Accuracy Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Tingkat Akurasi',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.accuracyGreen,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                accuracy,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.bannerGradientStart,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. Daun Herbal Popular
  // ===========================================================================
  Widget _buildPopularHerbsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daun Herbal Popular',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.titleText,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Paling sering dicari pekan ini',
          style: GoogleFonts.inter(
            fontSize: 12,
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
                      style: GoogleFonts.inter(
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

        // Popular Cards (Sambiloto & Daun Kelor)
        Row(
          children: [
            Expanded(
              child: _buildPopularHerbCard(
                title: 'Sambiloto',
                latinName: 'Andrographis paniculata',
                tags: const ['Antioksidan', 'Superfood', 'Antivirus'],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPopularHerbCard(
                title: 'Daun Kelor',
                latinName: 'Moringa oleifera',
                tags: const ['Antioksidan', 'Superfood', 'Antivirus'],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPopularHerbCard({
    required String title,
    required String latinName,
    required List<String> tags,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.titleText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            latinName,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tagBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tag,
                  style: GoogleFonts.inter(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tagText,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 5. Artikel Pilihan
  // ===========================================================================
  Widget _buildFeaturedArticlesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Artikel Pilihan',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.titleText,
          ),
        ),
        const SizedBox(height: 12),

        // Artikel 1
        _buildArticleItem(
          category: 'Tips Dokter',
          categoryBgColor: AppColors.tagDoctorBg,
          categoryTextColor: AppColors.tagDoctorText,
          timeAgo: '8 Menit Lalu',
          title: 'Waspadai Gejala Awal Serangan Jantung Sedini Mungkin',
          author: 'dr. Daana Hafidhil Islam S.Pk, M.Si.',
          imageUrl: 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=300&auto=format&fit=crop&q=80',
          fallbackIcon: Icons.medical_services_rounded,
        ),
        const SizedBox(height: 12),

        // Artikel 2
        _buildArticleItem(
          category: 'Uji Klinis',
          categoryBgColor: AppColors.tagClinicalBg,
          categoryTextColor: AppColors.tagClinicalText,
          timeAgo: '3 Hari Lalu',
          title: 'UNS Solo Jadi Pusat Pengembangan Obat Herbal',
          author: 'Prof. Dr. dr. Hartono, M.Si.',
          imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=300&auto=format&fit=crop&q=80',
          fallbackIcon: Icons.biotech_rounded,
        ),
      ],
    );
  }

  Widget _buildArticleItem({
    required String category,
    required Color categoryBgColor,
    required Color categoryTextColor,
    required String timeAgo,
    required String title,
    required String author,
    required String imageUrl,
    required IconData fallbackIcon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 78,
              height: 78,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.cardBorder,
                  child: const Center(
                    child: Icon(Icons.article_rounded, color: AppColors.bannerGradientStart, size: 28),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Article Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Tag + Time + Bookmark Icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: categoryBgColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        category,
                        style: GoogleFonts.inter(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: categoryTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '• $timeAgo',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.bookmark_border_rounded,
                      size: 18,
                      color: AppColors.subtitleText,
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Article Title
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleText,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),

                // Author
                Text(
                  author,
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    color: AppColors.mutedText,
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
  // 6. Floating Bottom Navigation Bar
  // ===========================================================================
  Widget _buildBottomNavigationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.navBarBg,
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: AppColors.navBarBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Home Tab
          _buildNavItem(
            icon: Icons.home_rounded,
            index: 0,
            hasBackgroundCircle: true,
          ),

          // Catalog Tab
          _buildNavItem(
            icon: Icons.format_list_bulleted_rounded,
            index: 1,
          ),

          // News / Articles Tab
          _buildNavItem(
            icon: Icons.newspaper_rounded,
            index: 2,
          ),

          // Bookmark Tab
          _buildNavItem(
            icon: Icons.bookmark_border_rounded,
            index: 3,
          ),

          // Scan Camera Action Button
          InkWell(
            onTap: () {
              // Action scan kamera
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.navBarScanButton,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navBarScanButton.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.crop_free_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required int index,
    bool hasBackgroundCircle = false,
  }) {
    final isSelected = _selectedNavIndex == index;

    return InkWell(
      onTap: () {
        setState(() => _selectedNavIndex = index);
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: (isSelected && hasBackgroundCircle)
              ? AppColors.navBarActive
              : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 22,
          color: (isSelected && hasBackgroundCircle)
              ? Colors.white
              : (isSelected ? AppColors.titleText : AppColors.navBarInactiveIcon),
        ),
      ),
    );
  }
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


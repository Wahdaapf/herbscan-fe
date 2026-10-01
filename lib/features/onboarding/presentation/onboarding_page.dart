import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// -- Data ----------------------------------------------------------------------

class OnboardingStep {
  final String imagePath;
  final String title;
  final String description;

  const OnboardingStep({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

const List<OnboardingStep> _steps = [
  OnboardingStep(
    imagePath: 'assets/images/onboarding/1.png',
    title: 'Kenali Daun Herbal\nHanya Lewat Foto',
    description:
        'Identifikasi ribuan jenis tanaman obat tradisional nusantara & dunia secara instan lengkap dengan khasiat, cara racik, dan panduan video terpercaya.',
  ),
  OnboardingStep(
    imagePath: 'assets/images/onboarding/2.png',
    title: 'Tersedia +500\nMacam Katalog',
    description:
        'Jelajahi koleksi lengkap tanaman herbal dari seluruh penjuru dunia. Temukan informasi detail setiap tanaman dengan mudah dan cepat.',
  ),
  OnboardingStep(
    imagePath: 'assets/images/onboarding/3.png',
    title: 'Manfaatkan Herbal\nUntuk Kesehatan',
    description:
        'Pelajari cara mengolah tanaman herbal menjadi obat alami yang efektif. Dapatkan panduan lengkap dari para ahli herbalogi terpercaya.',
  ),
];

// -- Colors --------------------------------------------------------------------

const _green = Color(0xFF2B9A52);
const _greenLight = Color(0xFF3DBE6A);
const _black = Color(0xFF000000);

// -- Page ----------------------------------------------------------------------

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  void _onNext() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _black,
      body: Stack(
        children: [
          // -- PageView -----------------------------------------------
          PageView.builder(
            controller: _pageController,
            itemCount: _steps.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (_, i) => _OnboardingSlide(step: _steps[i]),
          ),

          // -- Bottom Panel -------------------------------------------
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomPanel(
              currentPage: _currentPage,
              totalPages: _steps.length,
              onNext: _onNext,
            ),
          ),
        ],
      ),
    );
  }
}

// -- Slide ---------------------------------------------------------------------

class _OnboardingSlide extends StatelessWidget {
  final OnboardingStep step;

  const _OnboardingSlide({required this.step});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // -- Background image -------------------------------------
        Image.asset(
          step.imagePath,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF143D26),
            child: const Center(
              child: Icon(Icons.eco_rounded, size: 100, color: Colors.white24),
            ),
          ),
        ),

        // -- Multi-stop gradient overlay --------------------------
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.30, 0.58, 0.80, 1.0],
              colors: [
                Color(0x00000000),
                Color(0x00000000),
                Color(0xBB000000),
                Color(0xF0000000),
                Color(0xFF000000),
              ],
            ),
          ),
        ),

        // -- Text block -------------------------------------------
        Positioned(
          left: 26,
          right: 26,
          bottom: 210,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                step.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.22,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                step.description,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Color(0xB3FFFFFF),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  height: 1.65,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -- Bottom Panel --------------------------------------------------------------

class _BottomPanel extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;

  const _BottomPanel({
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = currentPage == totalPages - 1;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      color: _black,
      padding: EdgeInsets.fromLTRB(26, 18, 26, 20 + bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // -- Dot indicators -------------------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(totalPages, (i) {
              final active = i == currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                margin: const EdgeInsets.symmetric(horizontal: 3.5),
                width: active ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? _greenLight : const Color(0x47FFFFFF),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),

          const SizedBox(height: 22),

          // -- CTA button -----------------------------------------
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_green, _greenLight],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: _green.withOpacity(0.45),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  isLast ? 'Mulai Sekarang!' : 'Mulai Sekarang!',
                  style: GoogleFonts.inter(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

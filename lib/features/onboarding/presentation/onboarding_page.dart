import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:herbscan/core/storage/local_storage.dart';
import 'package:herbscan/shared/components/colors/app_colors.dart';
import 'package:herbscan/shared/components/buttons/app_button.dart';
import 'package:herbscan/shared/components/typography/app_typography.dart';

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
    title: 'Rekomendasi Olahan\nYang Lengkap',
    description:
        'Pelajari cara mengolah tanaman herbal menjadi obat alami yang efektif. Dapatkan panduan lengkap dari para ahli herbalogi terpercaya.',
  ),
];

// -- Page ----------------------------------------------------------------------

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    // Auto-scroll setiap 2 detik
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final next = (_currentPage + 1) % _steps.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  Future<void> _onButtonPressed() async {
    await LocalStorage.setString('has_seen_onboarding', 'true');
    if (mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
              onNext: _onButtonPressed,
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
          errorBuilder: (context, error, stackTrace) => Container(
            color: AppColors.mainGreen,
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
              stops: [0.0, 0.35, 0.60, 0.75, 1.0],
              colors: [
                Color(0x00FFFFFF),
                Color(0x00FFFFFF),
                Color(0xCCFFFFFF),
                Color(0xF5FFFFFF),
                Color(0xFFFFFFFF),
              ],
            ),
          ),
        ),

        // -- Text block -------------------------------------------
        Positioned(
          left: 26,
          right: 26,
          bottom: 175,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                step.title,
                textAlign: TextAlign.center,
                style: AppTypography.plusJakartaSans(
                  color: AppColors.black,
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
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 13.5,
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
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(26, 18, 26, 32 + bottomPadding),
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
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.onboardingDotActive
                      : AppColors.onboardingDotInactive,
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),

          const SizedBox(height: 22),

          // -- CTA button -----------------------------------------
          AppButton(label: 'Mulai Sekarang!', onPressed: onNext),
        ],
      ),
    );
  }
}

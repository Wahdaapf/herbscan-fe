import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/components/navigation/app_bottom_bar.dart';

/// Floating Bottom Bar untuk Halaman Detail Artikel
/// Dilengkapi dengan efek gradient background.
class DetailArtikelBottomBar extends StatelessWidget {
  const DetailArtikelBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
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
            currentIndex: 2, // Tab ke-3: Artikel aktif
            onTap: (index) {
              if (index == 0) {
                context.go('/dashboard');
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
    );
  }
}


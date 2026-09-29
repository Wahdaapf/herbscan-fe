import 'package:flutter/material.dart';
import '../../../shared/components/buttons/app_button.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppButton(
              label: 'Mulai Sekarang!',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

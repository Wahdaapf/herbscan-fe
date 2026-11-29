import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/components/typography/app_typography.dart';
import 'router.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'HerbScan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: AppTypography.textTheme(),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}

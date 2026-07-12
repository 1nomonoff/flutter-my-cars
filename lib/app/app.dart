import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:my_cards/app/theme/app_theme.dart';
import 'package:my_cards/app/theme/theme_mode_controller.dart';
import 'package:my_cards/features/cards/presentation/pages/cards_page.dart';

class MyCardsApp extends StatelessWidget {
  const MyCardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: _AppView());
  }
}

class _AppView extends ConsumerWidget {
  const _AppView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);

    return MaterialApp(
      title: 'Kartalarim',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const CardsPage(),
    );
  }
}

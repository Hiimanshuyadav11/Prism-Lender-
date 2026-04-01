import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/prism_theme.dart';
import 'router/app_router.dart';

void main() {
  runApp(const ProviderScope(child: PrismLenderApp()));
}

class PrismLenderApp extends ConsumerWidget {
  const PrismLenderApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'PRISM LENDER',
      theme: buildPrismTheme(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('hi'),
        Locale('en'),
      ],
      routerConfig: router,
    );
  }
}

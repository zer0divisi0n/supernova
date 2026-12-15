import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';
import 'router.dart';
import 'settings.dart';

class SupernovaApp extends ConsumerStatefulWidget {
  const SupernovaApp({super.key});

  @override
  ConsumerState<SupernovaApp> createState() => _SupernovaAppState();
}

class _SupernovaAppState extends ConsumerState<SupernovaApp> {
  final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = ref.watch(darkModeProvider);
    final touch =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final colors = dark ? FTheme.neutral.dark : FTheme.neutral.light;
    final theme = touch ? colors.touch : colors.desktop;
    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: ref.watch(appLanguageProvider),
      supportedLocales: supportedLanguages,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        FLocalizations.delegate,
      ],
      theme: theme.toApproximateMaterialTheme(),
      debugShowCheckedModeBanner: false,
      builder: (context, child) => FTheme(data: theme, child: child!),
    );
  }
}

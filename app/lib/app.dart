import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';
import 'router.dart';
import 'settings.dart';
import 'theme/theme.dart';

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
    final theme = appTheme(dark: dark);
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

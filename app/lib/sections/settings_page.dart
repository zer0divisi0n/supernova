import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../l10n/generated/app_localizations.dart';
import '../settings.dart';
import '../shell/choice_buttons.dart';

/// Language and theme.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.settingsLanguage, style: theme.typography.body.md),
        const SizedBox(height: 8),
        ChoiceButtons(
          choices: [
            for (final locale in supportedLanguages)
              (locale, _languageName(l10n, locale)),
          ],
          selected: ref.watch(appLanguageProvider),
          onChange: ref.read(appLanguageProvider.notifier).change,
        ),
        const SizedBox(height: 24),
        Text(l10n.settingsTheme, style: theme.typography.body.md),
        const SizedBox(height: 8),
        ChoiceButtons(
          choices: [(true, l10n.themeDark), (false, l10n.themeLight)],
          selected: ref.watch(darkModeProvider),
          onChange: (dark) =>
              ref.read(darkModeProvider.notifier).change(dark: dark),
        ),
      ],
    );
  }
}

String _languageName(AppLocalizations l10n, Locale locale) =>
    switch (locale.languageCode) {
      'de' => l10n.languageGerman,
      _ => l10n.languageEnglish,
    };

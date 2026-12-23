import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show showLicensePage;

import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import '../settings.dart';
import '../shell/choice_buttons.dart';
import '../widgets/diagnostics.dart';
import '../widgets/level_gate.dart';
import '../widgets/level_switch.dart';
import '../widgets/updates.dart';

/// Level, language, theme, About (independence notice, licenses) and, at Expert,
/// diagnostics.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (ref.read(projectProvider.notifier).readOnly) ...[
          Text(
            l10n.projectReadOnly,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.destructive,
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(l10n.settingsLevel, style: theme.typography.body.md),
        const SizedBox(height: 8),
        const LevelSwitch(),
        const SizedBox(height: 24),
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
        const SizedBox(height: 24),
        const UpdatesSection(),
        const SizedBox(height: 24),
        Text(l10n.settingsAbout, style: theme.typography.body.md),
        const SizedBox(height: 8),
        Text(l10n.independenceNotice, style: theme.typography.body.sm),
        const SizedBox(height: 8),
        Text(l10n.attributionNovaMac, style: theme.typography.body.sm),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FButton(
            size: .sm,
            mainAxisSize: .min,
            variant: .outline,
            onPress: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationLegalese: l10n.copyright,
            ),
            child: Text(l10n.licenses),
          ),
        ),
        const LevelGate(
          minimum: Level.expert,
          child: Padding(
            padding: EdgeInsets.only(top: 24),
            child: DiagnosticsPanel(),
          ),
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

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show SelectableText;
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import '../shell/choice_buttons.dart';

/// Opt-in update check (#55): a setting for the check at start, "Check now"
/// and the result.
class UpdatesSection extends ConsumerWidget {
  const UpdatesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final settings = ref.watch(projectProvider.select((p) => p.settings));
    final check = ref.watch(updateCheckProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.settingsUpdates, style: theme.typography.body.md),
        const SizedBox(height: 4),
        Text(l10n.updatesAtStart, style: theme.typography.body.sm),
        const SizedBox(height: 8),
        ChoiceButtons(
          choices: [(false, l10n.off), (true, l10n.on)],
          selected: settings.checkForUpdates,
          onChange: (on) => ref
              .read(projectProvider.notifier)
              .changeSettings(settings.copyWith(checkForUpdates: on)),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FButton(
            size: .sm,
            mainAxisSize: .min,
            variant: .outline,
            onPress: check is AsyncLoading
                ? null
                : ref.read(updateCheckProvider.notifier).check,
            child: Text(l10n.checkNow),
          ),
        ),
        if (check != null) ...[
          const SizedBox(height: 8),
          SelectableText(
            updateText(l10n, check),
            style: theme.typography.body.sm,
          ),
        ],
      ],
    );
  }
}

/// The result of an update check as shown to the user.
String updateText(AppLocalizations l10n, AsyncValue<UpdateResult> check) =>
    switch (check) {
      AsyncData(value: UpToDate()) => l10n.upToDate,
      AsyncData(value: UpdateAvailable(:final version, :final url)) =>
        l10n.updateAvailable(version, '$url'),
      AsyncData(value: UpdateUnknown()) || AsyncError() => l10n.updateUnknown,
      _ => l10n.checking,
    };

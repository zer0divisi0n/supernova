import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import '../shell/choice_buttons.dart';

/// Basic, Advanced, Expert.
///
/// shortcut: no PIN prompt yet; PINs are off by default and follow with #32.
class LevelSwitch extends ConsumerWidget {
  const LevelSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ChoiceButtons(
      choices: [
        (Level.basic, l10n.levelBasic),
        (Level.advanced, l10n.levelAdvanced),
        (Level.expert, l10n.levelExpert),
      ],
      selected: ref.watch(currentLevelProvider),
      onChange: ref.read(currentLevelProvider.notifier).change,
    );
  }
}

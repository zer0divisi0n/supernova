import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import 'choice_buttons.dart';

/// Title, Level switch and Arm button. [compact] puts the Level switch on
/// its own row for phones.
class AppHeader extends StatelessWidget {
  const AppHeader({required this.compact, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = Text(AppLocalizations.of(context).appTitle);
    if (!compact) {
      return FHeader(
        title: title,
        suffixes: const [
          LevelSwitch(),
          SizedBox(width: 16),
          ArmButton(compact: false),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FHeader(title: title, suffixes: const [ArmButton(compact: true)]),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: LevelSwitch(),
        ),
      ],
    );
  }
}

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

/// Arms Live Mode after confirmation; ends it without. [compact] shows
/// icons only, with the text as semantics label.
class ArmButton extends ConsumerWidget {
  const ArmButton({required this.compact, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (ref.watch(liveModeProvider)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FBadge(variant: .destructive, child: Text(l10n.liveArmed)),
          const SizedBox(width: 8),
          if (compact)
            FButton.icon(
              size: .sm,
              semanticsLabel: l10n.endLiveMode,
              onPress: ref.read(liveModeProvider.notifier).end,
              child: const Icon(FLucideIcons.square),
            )
          else
            FButton(
              size: .sm,
              mainAxisSize: .min,
              variant: .outline,
              onPress: ref.read(liveModeProvider.notifier).end,
              child: Text(l10n.endLiveMode),
            ),
        ],
      );
    }
    // The notifier outlives this widget, which is rebuilt when the layout
    // switches while the dialog is open.
    final liveMode = ref.read(liveModeProvider.notifier);
    Future<void> arm() async {
      if (await _confirmArm(context)) liveMode.arm();
    }

    if (compact) {
      return FButton.icon(
        size: .sm,
        variant: .destructive,
        semanticsLabel: l10n.armLiveMode,
        onPress: arm,
        child: const Icon(FLucideIcons.zap),
      );
    }
    return FButton(
      size: .sm,
      mainAxisSize: .min,
      variant: .destructive,
      prefix: const Icon(FLucideIcons.zap),
      onPress: arm,
      child: Text(l10n.armLiveMode),
    );
  }

  Future<bool> _confirmArm(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showFDialog<bool>(
      context: context,
      builder: (context, style, animation) => FDialog(
        animation: animation,
        builder: (context, style) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.armConfirmTitle, style: style.titleTextStyle),
            const SizedBox(height: 8),
            Text(l10n.armConfirmBody, style: style.bodyTextStyle),
            const SizedBox(height: 16),
            FButton(
              variant: .destructive,
              onPress: () => Navigator.of(context).pop(true),
              child: Text(l10n.arm),
            ),
            const SizedBox(height: 8),
            FButton(
              variant: .outline,
              onPress: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
    return confirmed ?? false;
  }
}

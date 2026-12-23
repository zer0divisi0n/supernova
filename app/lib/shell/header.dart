import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/confirmation.dart';

/// Title and Arm button; the Level is chosen in Settings. [compact] shows
/// icons only. On phones the [title] is the current section and [onSettings]
/// adds the Settings gear.
class AppHeader extends StatelessWidget {
  const AppHeader({
    required this.compact,
    this.title,
    this.onSettings,
    super.key,
  });

  final bool compact;
  final String? title;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = Text(this.title ?? l10n.appTitle);
    if (!compact) {
      return FHeader(title: title, suffixes: const [ArmButton(compact: false)]);
    }
    return FHeader(
      title: title,
      suffixes: [
        const ArmButton(compact: true),
        if (onSettings case final onSettings?) ...[
          const SizedBox(width: 4),
          FButton.icon(
            size: .sm,
            variant: .ghost,
            semanticsLabel: l10n.sectionSettings,
            onPress: onSettings,
            child: const Icon(FLucideIcons.settings),
          ),
        ],
      ],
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
      final confirmed = await confirmWrite(
        context,
        title: l10n.armConfirmTitle,
        body: l10n.armConfirmBody,
        confirmLabel: l10n.arm,
      );
      if (confirmed) liveMode.arm();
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
}

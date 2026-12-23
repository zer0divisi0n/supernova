import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/connection_text.dart';
import '../l10n/generated/app_localizations.dart';

/// Connection state of every LED Controller, with connect and disconnect.
class StatusBar extends ConsumerWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Wrap(
          spacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (ref.read(projectProvider.notifier).readOnly)
              Text(
                AppLocalizations.of(context).projectNotSaved,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.destructive,
                ),
              ),
            if (ref.watch(updateCheckProvider) case AsyncData(
              value: UpdateAvailable(:final version),
            ))
              Text(
                AppLocalizations.of(context).updateShort(version),
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.primary,
                ),
              ),
            for (final ledController in ref.watch(ledControllersProvider))
              _ConnectionStatus(ledController),
          ],
        ),
      ),
    );
  }
}

class _ConnectionStatus extends ConsumerWidget {
  const _ConnectionStatus(this.ledController);

  final LedController ledController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final provider = ledControllerConnectionProvider(ledController.id);
    final state = ref.watch(provider);
    final connection = ref.read(provider.notifier);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          FLucideIcons.circle,
          size: 10,
          color: switch (state) {
            Connected() => theme.colors.primary,
            Degraded() || Connecting() => theme.colors.mutedForeground,
            Lost() => theme.colors.destructive,
            Disconnected() => theme.colors.border,
          },
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l10n.connectionStatus(
              ledController.name,
              connectionText(l10n, state),
            ),
            style: theme.typography.body.sm,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        FButton(
          size: .xs,
          mainAxisSize: .min,
          variant: .ghost,
          onPress: state is Disconnected
              ? connection.connect
              : connection.disconnect,
          child: Text(state is Disconnected ? l10n.connect : l10n.disconnect),
        ),
      ],
    );
  }
}

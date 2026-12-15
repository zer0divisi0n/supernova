import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import 'connection_badge.dart';

/// The LED Controllers of the Project with status and connect action.
class LedControllerList extends ConsumerWidget {
  const LedControllerList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FTileGroup(
      label: Text(l10n.sectionLedControllers),
      children: [
        for (final ledController in ref.watch(ledControllersProvider))
          _tile(l10n, ref, ledController),
      ],
    );
  }

  FTile _tile(
    AppLocalizations l10n,
    WidgetRef ref,
    LedController ledController,
  ) {
    final provider = ledControllerConnectionProvider(ledController.id);
    final state = ref.watch(provider);
    final connection = ref.read(provider.notifier);
    final disconnected = state is Disconnected;
    return FTile(
      prefix: const Icon(FLucideIcons.radioTower),
      title: Text(ledController.name),
      subtitle: Text(ledController.model),
      details: ConnectionBadge(state),
      suffix: FButton(
        size: .sm,
        mainAxisSize: .min,
        variant: .outline,
        onPress: disconnected ? connection.connect : connection.disconnect,
        child: Text(disconnected ? l10n.connect : l10n.disconnect),
      ),
    );
  }
}

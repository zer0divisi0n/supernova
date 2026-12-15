import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import 'connection_badge.dart';

/// The LED Controllers of the Project with model, Endpoint, status and
/// connect action.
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
    final model = ref.watch(ledControllerModelProvider(ledController.id));
    final modelText = switch (model.value) {
      (:final name, outputs: final int outputs) => l10n.modelOutputs(
        name,
        outputs,
      ),
      (:final name, outputs: null) => name,
      null => l10n.modelUnknown,
    };
    final endpoint = switch (ledController.endpoint) {
      DemoEndpoint() => l10n.endpointDemo,
      TcpEndpoint(:final host, :final port) => '$host:$port',
    };
    return FTile(
      prefix: const Icon(FLucideIcons.radioTower),
      title: Text(ledController.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$modelText · $endpoint'),
          const SizedBox(height: 4),
          ConnectionBadge(state),
        ],
      ),
      suffix: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FButton(
            size: .sm,
            mainAxisSize: .min,
            variant: .outline,
            onPress: disconnected ? connection.connect : connection.disconnect,
            child: Text(disconnected ? l10n.connect : l10n.disconnect),
          ),
          if (ledController.endpoint is TcpEndpoint) ...[
            const SizedBox(width: 4),
            FButton.icon(
              size: .sm,
              variant: .ghost,
              semanticsLabel: l10n.remove,
              onPress: () => ref
                  .read(ledControllersProvider.notifier)
                  .remove(ledController.id),
              child: const Icon(FLucideIcons.trash2),
            ),
          ],
        ],
      ),
    );
  }
}

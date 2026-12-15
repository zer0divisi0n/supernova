import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/connection_text.dart';

/// The LED Controllers of the Project with their connection state.
class LedControllersPage extends ConsumerWidget {
  const LedControllersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ledControllers = ref.watch(ledControllersProvider);
    if (ledControllers.isEmpty) {
      return Center(child: Text(l10n.noLedControllers));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FTileGroup(
          label: Text(l10n.sectionLedControllers),
          children: [
            for (final ledController in ledControllers)
              FTile(
                prefix: const Icon(FLucideIcons.radioTower),
                title: Text(ledController.name),
                subtitle: Text(ledController.model),
                details: Text(
                  connectionText(
                    l10n,
                    ref.watch(
                      ledControllerConnectionProvider(ledController.id),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

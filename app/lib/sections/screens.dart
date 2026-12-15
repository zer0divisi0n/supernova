import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';

/// The Screens of every LED Controller, from the last known Screen Layout.
class ScreensPage extends ConsumerWidget {
  const ScreensPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final ledController in ref.watch(ledControllersProvider))
          FTileGroup(
            label: Text(ledController.name),
            children: [
              for (final screen in ref.watch(
                screenLayoutProvider(ledController.id),
              ))
                FTile(
                  prefix: const Icon(FLucideIcons.monitor),
                  title: Text(screen.name),
                  subtitle: Text(l10n.screenCabinets(screen.cabinets.length)),
                ),
            ],
          ),
      ],
    );
  }
}

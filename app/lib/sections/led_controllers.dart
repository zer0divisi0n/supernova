import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/add_led_controller.dart';
import '../widgets/led_controller_list.dart';

/// The LED Controllers of the Project; add one on the network by IP.
///
/// shortcut: finding LED Controllers on USB follows with USB serial (#4).
class LedControllersPage extends ConsumerWidget {
  const LedControllersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    Future<void> add() async {
      final entered = await askForLedController(
        context,
        isListed: (endpoint) => ref
            .read(ledControllersProvider)
            .any((c) => c.id == ledControllerIdOf(endpoint)),
      );
      if (entered == null) return;
      ref
          .read(ledControllersProvider.notifier)
          .add(name: entered.name, endpoint: entered.endpoint);
    }

    final addButton = Align(
      alignment: AlignmentDirectional.centerStart,
      child: FButton(
        size: .sm,
        mainAxisSize: .min,
        prefix: const Icon(FLucideIcons.plus),
        semanticsLabel: l10n.addLedController,
        onPress: add,
        child: Text(l10n.add),
      ),
    );
    if (ref.watch(ledControllersProvider).isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.noLedControllers),
            const SizedBox(height: 8),
            addButton,
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        addButton,
        const SizedBox(height: 16),
        const LedControllerList(),
      ],
    );
  }
}

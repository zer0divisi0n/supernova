import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/led_controller_list.dart';

/// The LED Controllers of the Project with their connection state.
class LedControllersPage extends ConsumerWidget {
  const LedControllersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(ledControllersProvider).isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).noLedControllers));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [LedControllerList()],
    );
  }
}

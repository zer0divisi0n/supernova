import 'package:flutter/widgets.dart';

import '../widgets/led_controller_list.dart';

/// The LED Controllers of the Project with their connection state.
class LedControllersPage extends StatelessWidget {
  const LedControllersPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: const [LedControllerList()],
  );
}

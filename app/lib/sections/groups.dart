import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'coming_soon.dart';

/// Groups of Screens across LED Controllers (#34).
class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComingSoon(icon: FLucideIcons.layoutGrid);
}

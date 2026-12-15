import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'coming_soon.dart';

/// All writes with their Snapshots (#50).
class JournalPage extends StatelessWidget {
  const JournalPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComingSoon(icon: FLucideIcons.history);
}

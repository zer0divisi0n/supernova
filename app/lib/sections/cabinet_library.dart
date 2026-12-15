import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'coming_soon.dart';

/// Cabinet Files available locally (#35).
class CabinetLibraryPage extends StatelessWidget {
  const CabinetLibraryPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComingSoon(icon: FLucideIcons.library);
}

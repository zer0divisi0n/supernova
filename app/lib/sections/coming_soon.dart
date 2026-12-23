import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../l10n/generated/app_localizations.dart';
import '../section.dart';

/// A section that follows in a later milestone.
class ComingSoon extends StatelessWidget {
  const ComingSoon({required this.section, super.key});

  final Section section;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(section.icon, size: 32, color: theme.colors.mutedForeground),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).comingSoon,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

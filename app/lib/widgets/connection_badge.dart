import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/connection_text.dart';
import '../l10n/generated/app_localizations.dart';

/// The connection state of one LED Controller as a badge.
class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge(this.state, {super.key});

  final ConnectionState state;

  @override
  Widget build(BuildContext context) => FBadge(
    variant: switch (state) {
      Connected() => .primary,
      Connecting() || Degraded() => .secondary,
      Lost() => .destructive,
      Disconnected() => .outline,
    },
    child: Text(connectionText(AppLocalizations.of(context), state)),
  );
}

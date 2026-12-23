import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/connection_text.dart';
import '../l10n/generated/app_localizations.dart';

const connectedGreen = Color(0xFF22C55E);
const _working = Color(0xFFF59E0B);
const _lost = Color(0xFFEF4444);

/// Fill of the [ConnectionDot]; null means hollow (disconnected).
Color? connectionColor(ConnectionState state) => switch (state) {
  Connected() => connectedGreen,
  Connecting() || Degraded() => _working,
  Lost() => _lost,
  Disconnected() => null,
};

/// A small circle for the connection state: green when connected.
class ConnectionDot extends StatelessWidget {
  const ConnectionDot(this.state, {super.key});

  final ConnectionState state;

  @override
  Widget build(BuildContext context) {
    final fill = connectionColor(state);
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: fill == null
            ? Border.all(color: context.theme.colors.mutedForeground)
            : null,
      ),
    );
  }
}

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
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConnectionDot(state),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            connectionText(AppLocalizations.of(context), state),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

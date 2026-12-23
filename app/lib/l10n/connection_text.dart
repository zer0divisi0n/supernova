import 'package:supernova_core/supernova_core.dart';

import 'generated/app_localizations.dart';

/// The connection state as shown to the user.
String connectionText(AppLocalizations l10n, ConnectionState state) =>
    switch (state) {
      Disconnected() => l10n.connectionDisconnected,
      Connecting(:final attempt) => l10n.connectionConnecting(attempt),
      Connected() => l10n.connectionConnected,
      Degraded(:final missed) => l10n.connectionDegraded(missed),
      Lost(:final retryIn) => l10n.connectionLost(retryIn.inSeconds),
    };

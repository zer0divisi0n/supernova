import 'package:supernova_core/supernova_core.dart';

import 'catalog_text.dart';
import 'generated/app_localizations.dart';

/// The message shown for an [error] from connections and Commands.
String errorText(AppLocalizations l10n, Object error) => switch (error) {
  TransportTimeout() => l10n.errorTimeout,
  TransportClosed() => l10n.errorConnectionClosed,
  RequestRejected(:final ack) => l10n.errorRejected(
    '0x${ack.toRadixString(16).padLeft(2, '0').toUpperCase()}',
  ),
  NotConnected() => l10n.errorNotConnected,
  InvalidInput(:final label) => l10n.errorInvalidInput(
    catalogText(l10n, label),
  ),
  FrameException() => l10n.errorInvalidResponse,
  Superseded() => l10n.errorSuperseded,
  _ => l10n.errorUnknown,
};

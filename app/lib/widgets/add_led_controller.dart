import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../l10n/generated/app_localizations.dart';

/// Asks for name, host and port of an LED Controller on the network; returns
/// what was entered, or null if cancelled. [isListed] rejects duplicates.
Future<({String name, TcpEndpoint endpoint})?> askForLedController(
  BuildContext context, {
  required bool Function(TcpEndpoint) isListed,
}) => showFDialog<({String name, TcpEndpoint endpoint})>(
  context: context,
  builder: (context, style, animation) => FDialog(
    animation: animation,
    builder: (context, style) =>
        _AddLedController(style: style, isListed: isListed),
  ),
);

/// The port is still open (#2): 5200 (NovaMac) or 15200 (official docs).
const _defaultPort = '5200';

final _hostName = RegExp(
  r'^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
  r'(\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*$',
);

/// The host as entered, without IPv6 brackets; null if it is neither an IP
/// address nor a host name. Digits-only names (e.g. 192.168.1.300) are
/// mistyped IPv4 addresses.
String? _parseHost(String input) {
  final host = input.startsWith('[') && input.endsWith(']')
      ? input.substring(1, input.length - 1)
      : input;
  if (InternetAddress.tryParse(host) != null) return host;
  if (RegExp(r'^[0-9.]+$').hasMatch(host)) return null;
  return _hostName.hasMatch(host) ? host : null;
}

class _AddLedController extends StatefulWidget {
  const _AddLedController({required this.style, required this.isListed});

  final FDialogStyle style;
  final bool Function(TcpEndpoint) isListed;

  @override
  State<_AddLedController> createState() => _AddLedControllerState();
}

class _AddLedControllerState extends State<_AddLedController> {
  var _name = '';
  var _host = '';
  var _port = _defaultPort;
  String? _error;

  void _submit(AppLocalizations l10n) {
    final host = _parseHost(_host.trim());
    final port = int.tryParse(_port.trim());
    if (host == null) {
      setState(() => _error = l10n.errorHost);
    } else if (port == null || port < 1 || port > 65535) {
      setState(() => _error = l10n.errorPort);
    } else if (widget.isListed(TcpEndpoint(host, port))) {
      setState(() => _error = l10n.errorDuplicate);
    } else {
      final name = _name.trim();
      Navigator.of(context).pop((
        name: name.isEmpty ? host : name,
        endpoint: TcpEndpoint(host, port),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.addLedController, style: widget.style.titleTextStyle),
        const SizedBox(height: 16),
        FTextField(
          label: Text(l10n.fieldName),
          autofocus: true,
          control: .managed(onChange: (v) => _name = v.text),
        ),
        const SizedBox(height: 8),
        FTextField(
          label: Text(l10n.fieldHost),
          control: .managed(onChange: (v) => _host = v.text),
        ),
        const SizedBox(height: 8),
        FTextField(
          label: Text(l10n.fieldPort),
          description: Text(l10n.fieldPortHint),
          control: .managed(
            initial: const TextEditingValue(text: _defaultPort),
            onChange: (v) => _port = v.text,
          ),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 8),
          Text(
            error,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.destructive,
            ),
          ),
        ],
        const SizedBox(height: 16),
        FButton(onPress: () => _submit(l10n), child: Text(l10n.add)),
        const SizedBox(height: 8),
        FButton(
          variant: .outline,
          onPress: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

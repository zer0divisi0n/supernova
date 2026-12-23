import 'dart:typed_data';

import 'codec.dart';
import 'register.dart';
import 'transport.dart';

/// An in-memory LED Controller: writes are kept, reads return them, unknown
/// registers read as zeros. Backs the demo LED Controller until real
/// connections exist, and works for tests too.
///
/// shortcut: one memory for all Targets; per-Receiving-Card values are not
/// modelled.
final class DemoTransport implements Transport {
  DemoTransport({Map<int, List<int>> registers = const {}})
    : _registers = {...registers};

  final Map<int, List<int>> _registers;
  var _open = false;

  @override
  Future<void> connect() async => _open = true;

  @override
  Future<void> disconnect() async => _open = false;

  @override
  Future<Uint8List> request(
    Uint8List frame, {
    required Duration timeout,
  }) async {
    if (!_open) throw const TransportClosed();
    final request = decodeRequest(frame);
    switch (request.access) {
      case RegisterWrite(:final register, :final data):
        _registers[register] = List.of(data);
        return encodeResponse(request);
      case RegisterRead(:final register, :final length):
        final stored = _registers[register] ?? const [];
        return encodeResponse(
          request,
          data: [
            for (var i = 0; i < length; i++) i < stored.length ? stored[i] : 0,
          ],
        );
    }
  }
}

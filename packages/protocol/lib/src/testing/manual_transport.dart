import 'dart:async';
import 'dart:typed_data';

import '../codec.dart';
import '../transport.dart';

/// A transport the test answers by hand: every request waits until the test
/// calls [respond] or [fail].
final class ManualTransport implements Transport {
  final sent = <Uint8List>[];
  final _pending = <Completer<Uint8List>>[];

  /// Number of requests sent but not yet answered.
  int get open => _pending.length;

  @override
  Future<void> connect() async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<Uint8List> request(Uint8List frame, {required Duration timeout}) {
    sent.add(frame);
    final completer = Completer<Uint8List>();
    _pending.add(completer);
    return completer.future;
  }

  /// Answers the oldest open request with a response mirroring it.
  void respond({int ack = 0x00, int? serial}) {
    final request = sent[sent.length - open];
    _pending
        .removeAt(0)
        .complete(okResponse(request, ack: ack, serial: serial));
  }

  void fail(Object error) => _pending.removeAt(0).completeError(error);
}

/// A response (`AA 55`) to [request] without data; ack 00 and the request's
/// serial number unless given.
Uint8List okResponse(Uint8List request, {int ack = 0x00, int? serial}) {
  final decoded = decodeRequest(request);
  return encodeResponse((
    serial: serial ?? decoded.serial,
    target: decoded.target,
    access: decoded.access,
  ), ack: ack);
}

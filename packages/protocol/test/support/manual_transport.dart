import 'dart:async';
import 'dart:typed_data';

import 'package:supernova_protocol/supernova_protocol.dart';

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

  /// Answers the oldest open request with an OK response mirroring it.
  void respond() {
    final request = sent[sent.length - open];
    _pending.removeAt(0).complete(okResponse(request));
  }

  void fail(Object error) => _pending.removeAt(0).completeError(error);
}

/// An OK response (`AA 55`, ack 00) to [request], with no data.
Uint8List okResponse(Uint8List request) {
  final frame = Uint8List(20)
    ..setRange(0, 18, request)
    ..[0] = 0xAA
    ..[1] = 0x55
    ..[4] = request[5]
    ..[5] = request[4]
    ..[16] = 0
    ..[17] = 0;
  var sum = 0x5555;
  for (var i = 2; i < 18; i++) {
    sum += frame[i];
  }
  frame
    ..[18] = sum & 0xFF
    ..[19] = sum >> 8 & 0xFF;
  return frame;
}

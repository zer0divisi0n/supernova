import 'dart:typed_data';

/// Sends finished frames to one LED Controller. Knows nothing about
/// Commands; TCP, USB serial and Capture replay implement it.
///
/// Exactly one request is open at a time: callers (the queue, #29) wait for
/// [request] to complete before sending the next frame.
abstract interface class Transport {
  Future<void> connect();

  /// Sends one complete request frame and completes with one complete
  /// response frame. Throws [TransportTimeout] after [timeout] and
  /// [TransportClosed] if the connection is not open or drops.
  Future<Uint8List> request(Uint8List frame, {required Duration timeout});

  Future<void> disconnect();
}

final class TransportTimeout implements Exception {
  const TransportTimeout(this.timeout);

  final Duration timeout;

  @override
  String toString() => 'TransportTimeout: no response within $timeout';
}

final class TransportClosed implements Exception {
  const TransportClosed([this.cause]);

  final Object? cause;

  @override
  String toString() => 'TransportClosed${cause == null ? '' : ': $cause'}';
}

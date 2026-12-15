import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'codec.dart';
import 'transport.dart';

/// Register frames over TCP (VX, MEE, H2, TB30). The port is still open:
/// 5200 (NovaMac) or 15200 (official docs), see #2.
///
/// shortcut: TB30 needs a login on TCP 16603 first; not supported yet (#3).
final class TcpTransport implements Transport {
  TcpTransport({
    required this.host,
    required this.port,
    this.connectTimeout = const Duration(seconds: 3),
  });

  final String host;
  final int port;
  final Duration connectTimeout;

  Socket? _socket;
  ResponseReader _reader = ResponseReader();
  ({int serial, Completer<Uint8List> completer})? _pending;

  @override
  Future<void> connect() async {
    await disconnect();
    final Socket socket;
    try {
      socket = await Socket.connect(host, port, timeout: connectTimeout);
    } on SocketException catch (e) {
      throw TransportClosed(e);
    }
    socket.setOption(SocketOption.tcpNoDelay, true);
    _socket = socket;
    _reader = ResponseReader();
    socket.listen(
      _received,
      onError: (Object error) => _closed(socket, error),
      onDone: () => _closed(socket, null),
      cancelOnError: true,
    );
    // Write errors (e.g. after a reset by the peer) surface here.
    unawaited(
      socket.done.then((_) {}, onError: (Object e) => _closed(socket, e)),
    );
  }

  @override
  Future<void> disconnect() async {
    final socket = _socket;
    if (socket == null) return;
    _closed(socket, null);
    socket.destroy();
  }

  @override
  Future<Uint8List> request(
    Uint8List frame, {
    required Duration timeout,
  }) async {
    final socket = _socket;
    if (socket == null) throw const TransportClosed();
    if (_pending != null) {
      throw StateError('Only one request may be open at a time');
    }
    final completer = Completer<Uint8List>();
    _pending = (serial: frame[3], completer: completer);
    socket.add(frame);
    try {
      return await completer.future.timeout(
        timeout,
        onTimeout: () => throw TransportTimeout(timeout),
      );
    } finally {
      if (identical(_pending?.completer, completer)) _pending = null;
    }
  }

  void _received(Uint8List bytes) {
    for (final frame in _reader.add(bytes)) {
      final pending = _pending;
      // A response without an open request, or to an earlier request that
      // timed out, is dropped.
      if (pending == null || frame[3] != pending.serial) continue;
      _pending = null;
      pending.completer.complete(frame);
    }
  }

  void _closed(Socket socket, Object? cause) {
    if (!identical(_socket, socket)) return;
    _socket = null;
    final pending = _pending;
    _pending = null;
    pending?.completer.completeError(TransportClosed(cause));
  }
}

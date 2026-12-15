import 'dart:async';

import 'capture.dart';
import 'codec.dart';
import 'connection_isolate.dart';
import 'queue.dart';
import 'register.dart';
import 'register_connection.dart';
import 'transport.dart';

/// A [RegisterConnection] whose transport and queue run in their own
/// isolate, spawned on [connect]. Lets providers hand out a connection
/// synchronously. A crashed isolate is replaced on the next [connect].
final class IsolateConnection implements RegisterConnection {
  IsolateConnection(this._createTransport);

  /// Runs inside the isolate.
  final Transport Function() _createTransport;

  /// Shared by concurrent connects, so only one isolate is spawned.
  Future<ConnectionIsolate>? _spawning;
  ConnectionIsolate? _isolate;
  var _closed = false;
  final _frames = StreamController<CaptureEntry>.broadcast();

  @override
  Stream<CaptureEntry> get frames => _frames.stream;

  ConnectionIsolate? get _live {
    final isolate = _isolate;
    return isolate == null || isolate.isDead ? null : isolate;
  }

  @override
  Future<void> connect() async {
    if (_closed) throw const TransportClosed('connection closed');
    var spawning = _spawning;
    if (spawning == null || (_isolate?.isDead ?? false)) {
      spawning = _spawning = ConnectionIsolate.spawn(_createTransport);
    }
    final ConnectionIsolate isolate;
    try {
      isolate = await spawning;
    } on Object {
      if (identical(_spawning, spawning)) _spawning = null;
      rethrow;
    }
    if (_closed) {
      isolate.close();
      throw const TransportClosed('connection closed');
    }
    if (!identical(_isolate, isolate)) {
      _isolate = isolate;
      isolate.frames.listen((frame) {
        if (!_frames.isClosed) _frames.add(frame);
      });
    }
    await isolate.connect();
  }

  @override
  Future<void> disconnect() async {
    if (_closed) return;
    await _live?.disconnect();
  }

  @override
  Future<RegisterResponse> send(
    RegisterTarget target,
    RegisterAccess access, {
    QueuePriority priority = QueuePriority.operation,
    Object? replaceKey,
  }) async {
    final isolate = _live;
    if (_closed || isolate == null) throw const TransportClosed();
    return isolate.send(
      target,
      access,
      priority: priority,
      replaceKey: replaceKey,
    );
  }

  @override
  void pauseMonitoring() => _live?.pauseMonitoring();

  @override
  void resumeMonitoring() => _live?.resumeMonitoring();

  @override
  void close() {
    _closed = true;
    unawaited(_frames.close());
    _isolate?.close();
    _spawning?.then((isolate) => isolate.close(), onError: (Object _) {});
  }
}

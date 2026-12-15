import 'codec.dart';
import 'connection_isolate.dart';
import 'queue.dart';
import 'register.dart';
import 'register_connection.dart';
import 'transport.dart';

/// A [RegisterConnection] whose transport and queue run in their own
/// isolate, spawned on the first [connect]. Lets providers hand out a
/// connection synchronously.
final class IsolateConnection implements RegisterConnection {
  IsolateConnection(this._createTransport);

  /// Runs inside the isolate.
  final Transport Function() _createTransport;
  ConnectionIsolate? _isolate;
  var _closed = false;

  @override
  Future<void> connect() async {
    if (_closed) throw const TransportClosed('connection closed');
    final isolate = _isolate ??= await ConnectionIsolate.spawn(
      _createTransport,
    );
    if (_closed) {
      isolate.close();
      throw const TransportClosed('connection closed');
    }
    await isolate.connect();
  }

  @override
  Future<void> disconnect() async => _isolate?.disconnect();

  @override
  Future<RegisterResponse> send(
    RegisterTarget target,
    RegisterAccess access, {
    QueuePriority priority = QueuePriority.operation,
    Object? replaceKey,
  }) async {
    final isolate = _isolate;
    if (_closed || isolate == null) throw const TransportClosed();
    return isolate.send(
      target,
      access,
      priority: priority,
      replaceKey: replaceKey,
    );
  }

  @override
  void pauseMonitoring() => _isolate?.pauseMonitoring();

  @override
  void resumeMonitoring() => _isolate?.resumeMonitoring();

  @override
  void close() {
    _closed = true;
    _isolate?.close();
  }
}

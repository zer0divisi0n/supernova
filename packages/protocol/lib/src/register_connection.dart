import 'dart:async';

import 'codec.dart';
import 'queue.dart';
import 'register.dart';
import 'transport.dart';

/// The connection the logic sends register requests through, either in its
/// own isolate (ConnectionIsolate) or in the current one ([LocalConnection]).
abstract interface class RegisterConnection {
  Future<void> connect();

  Future<void> disconnect();

  Future<RegisterResponse> send(
    RegisterTarget target,
    RegisterAccess access, {
    QueuePriority priority,
    Object? replaceKey,
  });

  void pauseMonitoring();

  void resumeMonitoring();

  /// Releases the connection for good.
  void close();
}

/// Transport and queue in the current isolate; for tests and replay.
final class LocalConnection implements RegisterConnection {
  LocalConnection(this._transport) : _queue = RequestQueue(_transport);

  final Transport _transport;
  final RequestQueue _queue;

  @override
  Future<void> connect() => _transport.connect();

  @override
  Future<void> disconnect() => _transport.disconnect();

  @override
  Future<RegisterResponse> send(
    RegisterTarget target,
    RegisterAccess access, {
    QueuePriority priority = QueuePriority.operation,
    Object? replaceKey,
  }) => _queue.send(target, access, priority: priority, replaceKey: replaceKey);

  @override
  void pauseMonitoring() => _queue.pauseMonitoring();

  @override
  void resumeMonitoring() => _queue.resumeMonitoring();

  @override
  void close() => unawaited(_transport.disconnect().catchError((_) {}));
}

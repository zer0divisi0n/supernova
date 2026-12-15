import 'dart:async';

import 'capture.dart';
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

  /// Every request frame with its response (null if none came), for the
  /// debug view and Captures (#53).
  Stream<CaptureEntry> get frames;

  /// The newest frames, also from before anyone listened to [frames].
  List<CaptureEntry> get recentFrames;

  /// Releases the connection for good.
  void close();
}

/// Transport and queue in the current isolate; for tests and replay.
final class LocalConnection implements RegisterConnection {
  LocalConnection(Transport transport) : _transport = transport {
    _queue = RequestQueue(TappedTransport(transport, _frames.add));
  }

  final Transport _transport;
  late final RequestQueue _queue;
  final _frames = FrameBuffer();

  @override
  Stream<CaptureEntry> get frames => _frames.stream;

  @override
  List<CaptureEntry> get recentFrames => _frames.recent;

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
  void close() {
    unawaited(_transport.disconnect().catchError((_) {}));
    _frames.close();
  }
}

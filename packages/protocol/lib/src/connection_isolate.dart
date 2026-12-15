import 'dart:async';
import 'dart:isolate';

import 'capture.dart';
import 'codec.dart';
import 'queue.dart';
import 'register.dart';
import 'register_connection.dart';
import 'transport.dart';

/// One connection running in its own isolate: transport and [RequestQueue]
/// live there, the logic talks to it through messages.
final class ConnectionIsolate implements RegisterConnection {
  ConnectionIsolate._(
    this._isolate,
    this._commands,
    this._replies,
    this._exits,
  ) {
    _replies.listen((message) {
      final (id, ok, value) = message as (int, bool, Object?);
      if (id == _frameEvent) {
        _frames.add(value! as CaptureEntry);
        return;
      }
      final completer = _open.remove(id)!;
      ok ? completer.complete(value) : completer.completeError(value!);
    });
  }

  /// Starts the isolate; [createTransport] runs inside it. Fails with
  /// [TransportClosed] if the isolate dies before it is ready.
  static Future<ConnectionIsolate> spawn(
    Transport Function() createTransport,
  ) async {
    final replies = ReceivePort();
    final exits = ReceivePort();
    final ready = Completer<SendPort>();
    final setup = ReceivePort()
      ..listen((port) => ready.complete(port as SendPort));
    ConnectionIsolate? connection;
    exits.listen((error) {
      final closed = TransportClosed(error ?? 'isolate exited');
      // Before ready: spawn fails. After: every open call fails instead of
      // waiting forever.
      if (!ready.isCompleted) ready.completeError(closed);
      connection?._died(closed);
    });
    final isolate = await Isolate.spawn(
      _main,
      (setup.sendPort, replies.sendPort, createTransport),
      debugName: 'connection',
      onExit: exits.sendPort,
      onError: exits.sendPort,
      errorsAreFatal: true,
    );
    try {
      final commands = await ready.future;
      return connection = ConnectionIsolate._(
        isolate,
        commands,
        replies,
        exits,
      );
    } catch (_) {
      replies.close();
      exits.close();
      rethrow;
    } finally {
      setup.close();
    }
  }

  final Isolate _isolate;
  final SendPort _commands;
  final ReceivePort _replies;
  final ReceivePort _exits;
  final _open = <int, Completer<Object?>>{};
  final _frames = FrameBuffer();

  @override
  Stream<CaptureEntry> get frames => _frames.stream;

  @override
  List<CaptureEntry> get recentFrames => _frames.recent;
  var _dead = false;

  /// Whether the isolate has exited or was closed; calls then fail at once.
  bool get isDead => _dead;
  var _nextId = 0;

  @override
  Future<void> connect() => _call(const _Connect());

  @override
  Future<void> disconnect() => _call(const _Disconnect());

  @override
  Future<RegisterResponse> send(
    RegisterTarget target,
    RegisterAccess access, {
    QueuePriority priority = QueuePriority.operation,
    Object? replaceKey,
  }) async =>
      await _call(_Send(target, access, priority, replaceKey))
          as RegisterResponse;

  @override
  void pauseMonitoring() {
    if (!_dead) _commands.send((-1, const _PauseMonitoring()));
  }

  @override
  void resumeMonitoring() {
    if (!_dead) _commands.send((-1, const _ResumeMonitoring()));
  }

  /// Stops the isolate; open calls fail with [TransportClosed].
  @override
  void close() {
    _isolate.kill();
    _replies.close();
    _exits.close();
    _died(const TransportClosed('isolate closed'));
  }

  void _died(TransportClosed error) {
    _dead = true;
    _replies.close();
    _frames.close();
    for (final completer in _open.values) {
      completer.completeError(error);
    }
    _open.clear();
  }

  Future<Object?> _call(_Message message) {
    if (_dead) return Future.error(const TransportClosed('isolate exited'));
    final id = _nextId++;
    final completer = _open[id] = Completer<Object?>();
    _commands.send((id, message));
    return completer.future;
  }
}

/// Reply id of a frame event; calls count up from 0.
const _frameEvent = -1;

sealed class _Message {
  const _Message();
}

final class _Connect extends _Message {
  const _Connect();
}

final class _Disconnect extends _Message {
  const _Disconnect();
}

final class _PauseMonitoring extends _Message {
  const _PauseMonitoring();
}

final class _ResumeMonitoring extends _Message {
  const _ResumeMonitoring();
}

final class _Send extends _Message {
  const _Send(this.target, this.access, this.priority, this.replaceKey);

  final RegisterTarget target;
  final RegisterAccess access;
  final QueuePriority priority;
  final Object? replaceKey;
}

void _main((SendPort, SendPort, Transport Function()) args) {
  final (setup, replies, createTransport) = args;
  final transport = createTransport();
  final queue = RequestQueue(
    TappedTransport(
      transport,
      (entry) => replies.send((_frameEvent, true, entry)),
    ),
  );
  final commands = ReceivePort();
  setup.send(commands.sendPort);

  commands.listen((message) async {
    final (id, command) = message as (int, _Message);
    try {
      Object? result;
      switch (command) {
        case _Connect():
          await transport.connect();
        case _Disconnect():
          await transport.disconnect();
        case _Send(
          :final target,
          :final access,
          :final priority,
          :final replaceKey,
        ):
          result = await queue.send(
            target,
            access,
            priority: priority,
            replaceKey: replaceKey,
          );
        case _PauseMonitoring():
          queue.pauseMonitoring();
        case _ResumeMonitoring():
          queue.resumeMonitoring();
      }
      if (id >= 0) replies.send((id, true, result));
    } catch (error, stackTrace) {
      if (id < 0) return;
      try {
        replies.send((id, false, error));
      } on ArgumentError {
        // The error cannot cross isolates; send its description instead.
        replies.send((id, false, RemoteError('$error', '$stackTrace')));
      }
    }
  });
}

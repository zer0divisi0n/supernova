import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

import 'catalog.dart';
import 'connection_state.dart';

part 'connection.g.dart';

/// How often a connected LED Controller is asked for its device ID.
const heartbeatInterval = Duration(seconds: 5);

/// The register connection to one LED Controller; owns its lifecycle (close
/// on dispose). Tests override it with a
/// Capture replay (#30), the demo LED Controller with its own (#56); the real
/// one is built from the LED Controller's endpoint (#3, #6).
@Riverpod(keepAlive: true)
RegisterConnection registerConnection(Ref ref, String ledControllerId) =>
    throw UnimplementedError('Endpoints follow with #3 and #6');

/// Riverpod must not retry connection providers: reconnecting is the state
/// machine's job, and writes are never retried.
Duration? _noRetry(int retryCount, Object error) => null;

/// Connection state of one LED Controller, driven by [transition]. Kept
/// alive so monitoring runs whether or not a view watches it.
@Riverpod(keepAlive: true, retry: _noRetry)
class LedControllerConnection extends _$LedControllerConnection {
  late RegisterConnection _link;
  Timer? _retry;
  Timer? _heartbeat;

  @override
  ConnectionState build(String ledControllerId) {
    _link = ref.watch(registerConnectionProvider(ledControllerId));
    ref.onDispose(() {
      _retry?.cancel();
      _heartbeat?.cancel();
    });
    return const Disconnected();
  }

  Future<void> connect() async {
    _apply(ConnectionEvent.connectRequested);
    await _tryConnect();
  }

  Future<void> disconnect() async {
    _apply(ConnectionEvent.disconnectRequested);
    await _link.disconnect();
  }

  /// Sends one register access, exactly once: a failed request is reported,
  /// never retried.
  Future<RegisterResponse> send(
    RegisterTarget target,
    RegisterAccess access, {
    QueuePriority priority = QueuePriority.operation,
    Object? replaceKey,
  }) async {
    if (state is! Connected && state is! Degraded) throw const NotConnected();
    try {
      final response = await _link.send(
        target,
        access,
        priority: priority,
        replaceKey: replaceKey,
      );
      _apply(ConnectionEvent.requestAnswered);
      return response;
    } on TransportTimeout {
      _apply(ConnectionEvent.requestTimedOut);
      rethrow;
    } on TransportClosed {
      _apply(ConnectionEvent.dropped);
      rethrow;
    }
  }

  Future<void> _tryConnect() async {
    try {
      await _link.connect();
      _apply(ConnectionEvent.connectSucceeded);
    } on Object {
      _apply(ConnectionEvent.connectFailed);
    }
  }

  void _apply(ConnectionEvent event) {
    final next = transition(state, event);
    if (next == state) return;
    state = next;
    _retry?.cancel();
    _retry = null;
    switch (next) {
      case Connected() || Degraded():
        _heartbeat ??= Timer.periodic(heartbeatInterval, (_) => _beat());
      case Lost(:final retryIn):
        _stopHeartbeat();
        _retry = Timer(retryIn, () {
          _apply(ConnectionEvent.retryDue);
          _tryConnect();
        });
      case Disconnected() || Connecting():
        _stopHeartbeat();
    }
  }

  void _stopHeartbeat() {
    _heartbeat?.cancel();
    _heartbeat = null;
  }

  Future<void> _beat() async {
    final step = deviceCommand('readDeviceId').resolve(const {}).single;
    try {
      await send(step.target, step.access, priority: QueuePriority.monitoring);
    } on Object {
      // The state machine has seen the failure; nothing else to do.
    }
  }
}

final class NotConnected implements Exception {
  const NotConnected();

  @override
  String toString() => 'NotConnected';
}

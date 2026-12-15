import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

import 'catalog.dart';
import 'connection_state.dart';
import 'demo.dart';

part 'connection.g.dart';

/// How often a connected LED Controller is asked for its device ID.
const heartbeatInterval = Duration(seconds: 5);

/// The register connection to one LED Controller, closed on dispose. Tests
/// override it with a Capture replay (#30).
///
/// shortcut: only the demo LED Controller (#56), in the current isolate since
/// it is in-memory; real ones run in a ConnectionIsolate and are built from
/// their endpoint with discovery (#6).
@Riverpod(keepAlive: true)
RegisterConnection registerConnection(Ref ref, String ledControllerId) {
  if (ledControllerId != demoLedController.id) {
    throw UnimplementedError('Endpoints follow with #6');
  }
  final connection = LocalConnection(demoTransport());
  ref.onDispose(connection.close);
  return connection;
}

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
  var _beating = false;

  /// Counts disconnects, so a connect that finishes after one is undone.
  var _session = 0;

  @override
  ConnectionState build(String ledControllerId) {
    _link = ref.watch(registerConnectionProvider(ledControllerId));
    ref.onDispose(() {
      _retry?.cancel();
      _heartbeat?.cancel();
    });
    return const Disconnected();
  }

  /// Connects if disconnected; otherwise the state machine is already on it.
  Future<void> connect() async {
    if (state is! Disconnected) return;
    _apply(ConnectionEvent.connectRequested);
    await _tryConnect();
  }

  Future<void> disconnect() async {
    _session++;
    _apply(ConnectionEvent.disconnectRequested);
    try {
      await _link.disconnect();
    } on Object {
      // Disconnected either way; the connection is rebuilt on the next
      // connect.
    }
  }

  /// Sends one register access, exactly once: a failed request is reported,
  /// never retried.
  ///
  /// shortcut: writes are not gated yet; confirmation and Snapshot come
  /// with #11 and #33, and only those call this for writes.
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
    } on RequestRejected {
      _apply(ConnectionEvent.requestAnswered);
      rethrow;
    } on TransportTimeout {
      _apply(ConnectionEvent.requestTimedOut);
      rethrow;
    } on TransportClosed {
      _apply(ConnectionEvent.dropped);
      rethrow;
    }
  }

  Future<void> _tryConnect() async {
    final session = _session;
    ConnectionEvent result;
    try {
      await _link.connect();
      result = ConnectionEvent.connectSucceeded;
    } on Object {
      result = ConnectionEvent.connectFailed;
    }
    if (session != _session || !ref.mounted) {
      // Disconnected (or disposed) while connecting: undo the connect.
      if (result == ConnectionEvent.connectSucceeded) {
        await _link.disconnect();
      }
      return;
    }
    _apply(result);
  }

  void _apply(ConnectionEvent event) {
    if (!ref.mounted) return;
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

  /// One heartbeat at a time: while monitoring is paused they do not pile
  /// up.
  Future<void> _beat() async {
    if (_beating) return;
    _beating = true;
    final step = deviceCommand('readDeviceId').resolve(const {}).single;
    try {
      await send(step.target, step.access, priority: QueuePriority.monitoring);
    } on Object {
      // The state machine has seen the failure; nothing else to do.
    } finally {
      _beating = false;
    }
  }
}

final class NotConnected implements Exception {
  const NotConnected();

  @override
  String toString() => 'NotConnected';
}

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

import 'catalog.dart';
import 'connection_state.dart';
import 'demo.dart';
import 'log.dart';
import 'model.dart';
import 'screen_layout.dart';

part 'connection.g.dart';

/// How often a connected LED Controller is asked for its device ID.
const heartbeatInterval = Duration(seconds: 5);

/// The register connection to one LED Controller, built from its Endpoint
/// and closed on dispose. TCP runs in its own isolate; the in-memory demo
/// stays in the current one. Tests override it with a Capture replay (#30).
@Riverpod(keepAlive: true, retry: noRetry)
RegisterConnection registerConnection(Ref ref, String ledControllerId) {
  final ledController = ref
      .read(ledControllersProvider)
      .firstWhere(
        (c) => c.id == ledControllerId,
        orElse: () =>
            throw StateError('Unknown LED Controller $ledControllerId'),
      );
  final RegisterConnection connection = switch (ledController.endpoint) {
    DemoEndpoint() => LocalConnection(demoTransport()),
    TcpEndpoint(:final host, :final port) => IsolateConnection(
      () => TcpTransport(host: host, port: port),
    ),
  };
  ref.onDispose(connection.close);
  return connection;
}

/// Riverpod must not retry connection providers: reconnecting is the state
/// machine's job, and writes are never retried.
Duration? noRetry(int retryCount, Object error) => null;

/// Connection state of one LED Controller, driven by [transition]. Kept
/// alive so monitoring runs whether or not a view watches it.
@Riverpod(keepAlive: true, retry: noRetry)
class LedControllerConnection extends _$LedControllerConnection {
  Timer? _retry;
  Timer? _heartbeat;
  var _beating = false;

  /// Counts disconnects, so a connect that finishes after one is undone.
  var _session = 0;

  @override
  ConnectionState build(String ledControllerId) {
    ref.onDispose(() {
      _retry?.cancel();
      _heartbeat?.cancel();
    });
    return const Disconnected();
  }

  Log get _log => ref.read(logProvider.notifier);

  RegisterConnection get _link =>
      ref.read(registerConnectionProvider(ledControllerId));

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
    } on RequestRejected catch (e) {
      _log.warning(ledControllerId, 'Request rejected', error: e);
      _apply(ConnectionEvent.requestAnswered);
      rethrow;
    } on TransportTimeout catch (e) {
      _log.warning(ledControllerId, 'Request timed out', error: e);
      _apply(ConnectionEvent.requestTimedOut);
      rethrow;
    } on TransportClosed catch (e) {
      _log.warning(ledControllerId, 'Connection dropped', error: e);
      _apply(ConnectionEvent.dropped);
      rethrow;
    }
  }

  Future<void> _tryConnect() async {
    final session = _session;
    // Kept, so the connect can be undone even after this notifier is gone.
    final link = _link;
    ConnectionEvent result;
    try {
      await link.connect();
      result = ConnectionEvent.connectSucceeded;
    } on Object catch (e) {
      if (ref.mounted) {
        _log.warning(ledControllerId, 'Connect failed', error: e);
      }
      result = ConnectionEvent.connectFailed;
    }
    if (session != _session || !ref.mounted) {
      // Disconnected (or disposed) while connecting: undo the connect.
      if (result == ConnectionEvent.connectSucceeded) {
        await link.disconnect();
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
    _log.info(ledControllerId, '$next');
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

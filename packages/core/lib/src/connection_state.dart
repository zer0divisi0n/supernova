import 'dart:math';

/// State of the connection to one LED Controller.
sealed class ConnectionState {
  const ConnectionState();
}

final class Disconnected extends ConnectionState {
  const Disconnected();

  @override
  bool operator ==(Object other) => other is Disconnected;

  @override
  int get hashCode => (Disconnected).hashCode;

  @override
  String toString() => 'Disconnected';
}

final class Connecting extends ConnectionState {
  const Connecting({required this.attempt});

  /// 1 for the first try, counting up while reconnecting.
  final int attempt;

  @override
  bool operator ==(Object other) =>
      other is Connecting && other.attempt == attempt;

  @override
  int get hashCode => Object.hash(Connecting, attempt);

  @override
  String toString() => 'Connecting(attempt: $attempt)';
}

final class Connected extends ConnectionState {
  const Connected();

  @override
  bool operator ==(Object other) => other is Connected;

  @override
  int get hashCode => (Connected).hashCode;

  @override
  String toString() => 'Connected';
}

/// Connected, but recent requests timed out.
final class Degraded extends ConnectionState {
  const Degraded({required this.missed});

  /// Timeouts in a row.
  final int missed;

  @override
  bool operator ==(Object other) => other is Degraded && other.missed == missed;

  @override
  int get hashCode => Object.hash(Degraded, missed);

  @override
  String toString() => 'Degraded(missed: $missed)';
}

/// The connection broke; the app reconnects after [retryIn].
final class Lost extends ConnectionState {
  const Lost({required this.attempt, required this.retryIn});

  /// The connect attempt that failed; 0 if an open connection broke.
  final int attempt;
  final Duration retryIn;

  @override
  bool operator ==(Object other) =>
      other is Lost && other.attempt == attempt && other.retryIn == retryIn;

  @override
  int get hashCode => Object.hash(Lost, attempt, retryIn);

  @override
  String toString() => 'Lost(attempt: $attempt, retryIn: $retryIn)';
}

enum ConnectionEvent {
  connectRequested,
  connectSucceeded,
  connectFailed,
  requestAnswered,
  requestTimedOut,
  dropped,
  retryDue,
  disconnectRequested,
}

/// Timeouts in a row after which a connection counts as lost.
const maxMissed = 3;

/// Pause before reconnect [attempt]: 1 s, doubling, at most 30 s.
Duration reconnectDelay(int attempt) =>
    Duration(seconds: min(30, 1 << (max(attempt, 1) - 1).clamp(0, 5)));

/// The state after [event]. Events that do not apply change nothing.
ConnectionState transition(ConnectionState state, ConnectionEvent event) =>
    switch ((state, event)) {
      (_, ConnectionEvent.disconnectRequested) => const Disconnected(),
      (Disconnected(), ConnectionEvent.connectRequested) => const Connecting(
        attempt: 1,
      ),
      (Connecting(), ConnectionEvent.connectSucceeded) => const Connected(),
      (Connecting(:final attempt), ConnectionEvent.connectFailed) => Lost(
        attempt: attempt,
        retryIn: reconnectDelay(attempt),
      ),
      (Lost(:final attempt), ConnectionEvent.retryDue) => Connecting(
        attempt: attempt + 1,
      ),
      (Connected() || Degraded(), ConnectionEvent.requestAnswered) =>
        const Connected(),
      (Connected(), ConnectionEvent.requestTimedOut) => const Degraded(
        missed: 1,
      ),
      (Degraded(:final missed), ConnectionEvent.requestTimedOut) =>
        missed + 1 >= maxMissed ? _broken : Degraded(missed: missed + 1),
      (Connected() || Degraded(), ConnectionEvent.dropped) => _broken,
      _ => state,
    };

final _broken = Lost(attempt: 0, retryIn: reconnectDelay(1));

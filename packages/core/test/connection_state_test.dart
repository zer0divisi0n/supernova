import 'package:supernova_core/supernova_core.dart';
import 'package:test/test.dart';

void main() {
  group('transition', () {
    test('connect: disconnected → connecting → connected', () {
      final connecting = transition(
        const Disconnected(),
        ConnectionEvent.connectRequested,
      );
      expect(connecting, const Connecting(attempt: 1));
      expect(
        transition(connecting, ConnectionEvent.connectSucceeded),
        const Connected(),
      );
    });

    test('a failed connect is lost and retried with growing back-off', () {
      var state = transition(
        const Connecting(attempt: 1),
        ConnectionEvent.connectFailed,
      );
      expect(state, const Lost(attempt: 1, retryIn: Duration(seconds: 1)));

      state = transition(state, ConnectionEvent.retryDue);
      expect(state, const Connecting(attempt: 2));
      state = transition(state, ConnectionEvent.connectFailed);
      expect(state, const Lost(attempt: 2, retryIn: Duration(seconds: 2)));
    });

    test('timeouts degrade the connection, three in a row lose it', () {
      var state = transition(
        const Connected(),
        ConnectionEvent.requestTimedOut,
      );
      expect(state, const Degraded(missed: 1));
      state = transition(state, ConnectionEvent.requestTimedOut);
      expect(state, const Degraded(missed: 2));
      state = transition(state, ConnectionEvent.requestTimedOut);
      expect(state, const Lost(attempt: 0, retryIn: Duration(seconds: 1)));
    });

    test('an answered request heals a degraded connection', () {
      expect(
        transition(const Degraded(missed: 2), ConnectionEvent.requestAnswered),
        const Connected(),
      );
    });

    test('a dropped connection is lost', () {
      expect(
        transition(const Connected(), ConnectionEvent.dropped),
        const Lost(attempt: 0, retryIn: Duration(seconds: 1)),
      );
    });

    test('disconnect ends every state', () {
      for (final state in const <ConnectionState>[
        Connecting(attempt: 1),
        Connected(),
        Degraded(missed: 1),
        Lost(attempt: 3, retryIn: Duration(seconds: 4)),
      ]) {
        expect(
          transition(state, ConnectionEvent.disconnectRequested),
          const Disconnected(),
        );
      }
    });

    test('events that do not apply leave the state unchanged', () {
      expect(
        transition(const Disconnected(), ConnectionEvent.requestTimedOut),
        const Disconnected(),
      );
      expect(
        transition(const Connected(), ConnectionEvent.connectRequested),
        const Connected(),
      );
    });
  });

  test('reconnect back-off doubles up to 30 seconds', () {
    expect(
      [for (var attempt = 1; attempt <= 7; attempt++) reconnectDelay(attempt)],
      const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 4),
        Duration(seconds: 8),
        Duration(seconds: 16),
        Duration(seconds: 30),
        Duration(seconds: 30),
      ],
    );
  });
}

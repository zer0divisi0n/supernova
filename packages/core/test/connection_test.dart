import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:riverpod/riverpod.dart';
import 'package:supernova_core/supernova_core.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _id = 'vx1000';
const _brightness = RegisterWrite(0x02000001, [0xFF]);

Uint8List _brightnessFrame(int serial) => encodeRequest(
  RegisterTarget.allReceivingCards,
  _brightness,
  serial: serial,
);

Uint8List _heartbeatFrame(int serial) => encodeRequest(
  RegisterTarget.ledController,
  const RegisterRead(0x00000002, 2),
  serial: serial,
);

/// A Capture entry; a `null` response replays a timeout.
CaptureEntry _entry(Uint8List request, {bool answered = true}) => CaptureEntry(
  timestamp: DateTime.utc(2026),
  request: request,
  response: answered ? okResponse(request) : null,
);

/// Fails the first [failures] connects, then behaves like [inner].
final class _FlakyTransport implements Transport {
  _FlakyTransport(this.inner, {required this.failures});

  final Transport inner;
  int failures;
  var connects = 0;

  @override
  Future<void> connect() async {
    connects++;
    if (failures-- > 0) throw const TransportClosed('refused');
    await inner.connect();
  }

  @override
  Future<void> disconnect() => inner.disconnect();

  @override
  Future<Uint8List> request(Uint8List frame, {required Duration timeout}) =>
      inner.request(frame, timeout: timeout);
}

ProviderContainer _container(Transport transport) => ProviderContainer.test(
  overrides: [
    registerConnectionProvider.overrideWith(
      (ref, id) => LocalConnection(transport),
    ),
  ],
);

void main() {
  test('connects and sends through the connection of the LED Controller', () {
    fakeAsync((async) {
      final container = _container(
        ReplayTransport(Capture([_entry(_brightnessFrame(0))])),
      );
      final connection = container.read(
        ledControllerConnectionProvider(_id).notifier,
      );

      connection.connect();
      async.flushMicrotasks();
      expect(
        container.read(ledControllerConnectionProvider(_id)),
        const Connected(),
      );

      RegisterResponse? response;
      connection
          .send(RegisterTarget.allReceivingCards, _brightness)
          .then((r) => response = r);
      async.flushMicrotasks();
      expect(response!.ok, isTrue);
    });
  });

  test('sending without a connection fails', () {
    fakeAsync((async) {
      final container = _container(ReplayTransport(Capture(const [])));
      Object? error;
      container
          .read(ledControllerConnectionProvider(_id).notifier)
          .send(RegisterTarget.allReceivingCards, _brightness)
          .then<void>((_) {}, onError: (Object e) => error = e);
      async.flushMicrotasks();

      expect(error, isA<NotConnected>());
    });
  });

  test('a failed connect is retried after the back-off', () {
    fakeAsync((async) {
      final transport = _FlakyTransport(
        ReplayTransport(Capture(const [])),
        failures: 1,
      );
      final container = _container(transport);

      container.read(ledControllerConnectionProvider(_id).notifier).connect();
      async.flushMicrotasks();
      expect(
        container.read(ledControllerConnectionProvider(_id)),
        const Lost(attempt: 1, retryIn: Duration(seconds: 1)),
      );

      async.elapse(const Duration(seconds: 1));
      expect(
        container.read(ledControllerConnectionProvider(_id)),
        const Connected(),
      );
      expect(transport.connects, 2);
    });
  });

  test('a write that timed out is never sent again', () {
    fakeAsync((async) {
      final recorder = RecordingTransport(
        ReplayTransport(
          Capture([_entry(_brightnessFrame(0), answered: false)]),
        ),
      );
      final container = _container(recorder);
      final connection = container.read(
        ledControllerConnectionProvider(_id).notifier,
      );
      connection.connect();
      async.flushMicrotasks();

      Object? error;
      connection
          .send(RegisterTarget.allReceivingCards, _brightness)
          .then<void>((_) {}, onError: (Object e) => error = e);
      async.flushMicrotasks();
      expect(error, isA<TransportTimeout>());
      expect(
        container.read(ledControllerConnectionProvider(_id)),
        const Degraded(missed: 1),
      );

      async.elapse(heartbeatInterval - const Duration(milliseconds: 1));
      expect(recorder.capture.entries, hasLength(1));
    });
  });

  test('missed heartbeats lose the connection, then it reconnects', () {
    fakeAsync((async) {
      final container = _container(
        ReplayTransport(
          Capture([
            for (var serial = 0; serial < 3; serial++)
              _entry(_heartbeatFrame(serial), answered: false),
          ]),
        ),
      );
      final states = <ConnectionState>[];
      container.listen(
        ledControllerConnectionProvider(_id),
        (_, next) => states.add(next),
      );

      container.read(ledControllerConnectionProvider(_id).notifier).connect();
      async.elapse(heartbeatInterval * 3 + const Duration(seconds: 1));

      expect(states, const [
        Connecting(attempt: 1),
        Connected(),
        Degraded(missed: 1),
        Degraded(missed: 2),
        Lost(attempt: 0, retryIn: Duration(seconds: 1)),
        Connecting(attempt: 1),
        Connected(),
      ]);
    });
  });

  test('disconnect stops reconnecting', () {
    fakeAsync((async) {
      final transport = _FlakyTransport(
        ReplayTransport(Capture(const [])),
        failures: 100,
      );
      final container = _container(transport);
      final connection = container.read(
        ledControllerConnectionProvider(_id).notifier,
      );

      connection.connect();
      async.flushMicrotasks();
      connection.disconnect();
      async.elapse(const Duration(minutes: 1));

      expect(
        container.read(ledControllerConnectionProvider(_id)),
        const Disconnected(),
      );
      expect(transport.connects, 1);
    });
  });
}

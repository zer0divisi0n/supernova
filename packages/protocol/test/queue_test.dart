import 'package:fake_async/fake_async.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _cards = RegisterTarget.allReceivingCards;

/// A write whose single data byte identifies it in the sent frames.
RegisterWrite _write(int marker) => RegisterWrite(0x02000001, [marker]);

/// The marker byte of every frame the transport has seen.
List<int> _markers(ManualTransport transport) => [
  for (final frame in transport.sent) frame[18],
];

void main() {
  late ManualTransport transport;
  late RequestQueue queue;

  setUp(() {
    transport = ManualTransport();
    queue = RequestQueue(transport);
  });

  test('keeps exactly one request open', () {
    fakeAsync((async) {
      queue
        ..send(_cards, _write(1))
        ..send(_cards, _write(2));
      async.flushMicrotasks();
      expect(_markers(transport), [1]);

      transport.respond();
      async.flushMicrotasks();
      expect(_markers(transport), [1, 2]);
      expect(transport.open, 1);
    });
  });

  test('completes with the decoded response', () {
    fakeAsync((async) {
      RegisterResponse? response;
      queue.send(_cards, _write(1)).then((r) => response = r);
      async.flushMicrotasks();
      transport.respond();
      async.flushMicrotasks();

      expect(response!.ok, isTrue);
      expect(response!.register, 0x02000001);
    });
  });

  test('sends real-time before operation before monitoring', () {
    fakeAsync((async) {
      queue.send(_cards, _write(0));
      async.flushMicrotasks();
      queue
        ..send(_cards, _write(3), priority: QueuePriority.monitoring)
        ..send(_cards, _write(2), priority: QueuePriority.operation)
        ..send(_cards, _write(1), priority: QueuePriority.realtime);

      for (var i = 0; i < 4; i++) {
        async.flushMicrotasks();
        transport.respond();
      }
      async.flushMicrotasks();

      expect(_markers(transport), [0, 1, 2, 3]);
    });
  });

  test('replaces a pending real-time value of the same Command', () {
    fakeAsync((async) {
      Object? error;
      queue.send(_cards, _write(0));
      async.flushMicrotasks();
      queue
          .send(
            _cards,
            _write(10),
            priority: QueuePriority.realtime,
            replaceKey: 'setBrightness',
          )
          .then<void>((_) {}, onError: (Object e) => error = e);
      queue.send(
        _cards,
        _write(20),
        priority: QueuePriority.realtime,
        replaceKey: 'setBrightness',
      );

      for (var i = 0; i < 2; i++) {
        async.flushMicrotasks();
        transport.respond();
      }
      async.flushMicrotasks();

      expect(_markers(transport), [0, 20]);
      expect(error, isA<Superseded>());
    });
  });

  test('sends at most one real-time request per 100 ms', () {
    fakeAsync((async) {
      for (var i = 1; i <= 3; i++) {
        queue.send(_cards, _write(i), priority: QueuePriority.realtime);
      }
      void answerAll() {
        async.flushMicrotasks();
        while (transport.open > 0) {
          transport.respond();
          async.flushMicrotasks();
        }
      }

      answerAll();
      expect(_markers(transport), [1]);
      async.elapse(const Duration(milliseconds: 99));
      answerAll();
      expect(_markers(transport), [1]);
      async.elapse(const Duration(milliseconds: 1));
      answerAll();
      expect(_markers(transport), [1, 2]);
      async.elapse(const Duration(milliseconds: 100));
      answerAll();
      expect(_markers(transport), [1, 2, 3]);
    });
  });

  test('other priorities are not held back by the real-time limit', () {
    fakeAsync((async) {
      queue
        ..send(_cards, _write(1), priority: QueuePriority.realtime)
        ..send(_cards, _write(2), priority: QueuePriority.realtime)
        ..send(_cards, _write(3), priority: QueuePriority.operation);
      async.flushMicrotasks();
      transport.respond();
      async.flushMicrotasks();

      expect(_markers(transport), [1, 3]);
    });
  });

  test('holds monitoring while paused', () {
    fakeAsync((async) {
      queue
        ..pauseMonitoring()
        ..send(_cards, _write(1), priority: QueuePriority.monitoring)
        ..send(_cards, _write(2));
      async.flushMicrotasks();
      transport.respond();
      async.flushMicrotasks();
      expect(_markers(transport), [2]);

      queue.resumeMonitoring();
      async.flushMicrotasks();
      expect(_markers(transport), [2, 1]);
    });
  });

  test('a failed request is not retried and the queue moves on', () {
    fakeAsync((async) {
      Object? error;
      queue
          .send(_cards, _write(1))
          .then<void>((_) {}, onError: (Object e) => error = e);
      queue.send(_cards, _write(2));
      async.flushMicrotasks();
      transport.fail(const TransportTimeout(Duration(seconds: 2)));
      async.flushMicrotasks();

      expect(error, isA<TransportTimeout>());
      expect(_markers(transport), [1, 2]);
    });
  });

  test('a response with a different serial number is rejected', () {
    fakeAsync((async) {
      Object? error;
      queue
          .send(_cards, _write(1))
          .then<void>((_) {}, onError: (Object e) => error = e);
      async.flushMicrotasks();
      transport.sent.last[3] = 7;
      transport.respond();
      async.flushMicrotasks();

      expect(
        error,
        isA<FrameException>().having(
          (e) => e.reason,
          'reason',
          FrameError.serialMismatch,
        ),
      );
    });
  });

  test('a response with a non-zero ack fails as rejected', () {
    fakeAsync((async) {
      Object? error;
      queue
          .send(_cards, _write(1))
          .then<void>((_) {}, onError: (Object e) => error = e);
      async.flushMicrotasks();
      transport.respond(ack: 0x01);
      async.flushMicrotasks();

      expect(error, isA<RequestRejected>().having((e) => e.ack, 'ack', 0x01));
    });
  });
}

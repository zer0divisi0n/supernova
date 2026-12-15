import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

void main() {
  test('runs transport and queue in their own isolate', () async {
    final capture = Capture([
      CaptureEntry(
        timestamp: DateTime.utc(2026),
        request: hex(
          '55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b',
        ),
        response: hex(
          'aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 54 5a',
        ),
      ),
    ]);
    final connection = await ConnectionIsolate.spawn(
      () => ReplayTransport(capture),
    );
    addTearDown(connection.close);

    await connection.connect();
    final response = await connection.send(
      RegisterTarget.allReceivingCards,
      const RegisterWrite(0x02000001, [0xFF]),
      priority: QueuePriority.realtime,
      replaceKey: 'setBrightness',
    );
    expect(response.ok, isTrue);
    expect(response.register, 0x02000001);

    // The Capture is used up: the error crosses back from the isolate.
    expect(
      connection.send(
        RegisterTarget.allReceivingCards,
        const RegisterWrite(0x02000001, [0x00]),
      ),
      throwsA(isA<CaptureMismatch>()),
    );
  });

  test('fails instead of hanging when the transport cannot be created', () {
    expect(
      ConnectionIsolate.spawn(() => throw StateError('no transport')),
      throwsA(isA<TransportClosed>()),
    );
  });
}

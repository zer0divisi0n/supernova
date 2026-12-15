import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _timeout = Duration(seconds: 1);

void main() {
  test('answers the official brightness frame with the official OK', () async {
    final transport = DemoTransport();
    await transport.connect();

    expect(
      await transport.request(
        hex('55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b'),
        timeout: _timeout,
      ),
      hex('aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 54 5a'),
    );
  });

  test('keeps written values and returns them on read', () async {
    final transport = DemoTransport();
    await transport.connect();
    final queue = RequestQueue(transport);

    await queue.send(
      RegisterTarget.allReceivingCards,
      const RegisterWrite(0x02000001, [0x7F]),
    );
    final response = await queue.send(
      RegisterTarget.allReceivingCards,
      const RegisterRead(0x02000001, 1),
    );

    expect(response.data, [0x7F]);
  });

  test('reads the seeded device ID', () async {
    final transport = DemoTransport(
      registers: {
        0x00000002: [0x01, 0x27],
      },
    );
    await transport.connect();

    final response = await RequestQueue(transport)
        .send(RegisterTarget.ledController, const RegisterRead(0x00000002, 2));

    expect(response.data, [0x01, 0x27]);
  });

  test('unknown registers read as zeros', () async {
    final transport = DemoTransport();
    await transport.connect();

    final response = await RequestQueue(transport)
        .send(RegisterTarget.ledController, const RegisterRead(0x0A000000, 3));

    expect(response.data, [0, 0, 0]);
  });

  test('is closed before connect', () {
    expect(
      DemoTransport().request(
        hex('55 aa 00 00 fe 00 00 00 00 00 00 00 02 00 00 00 02 00 57 56'),
        timeout: _timeout,
      ),
      throwsA(isA<TransportClosed>()),
    );
  });
}

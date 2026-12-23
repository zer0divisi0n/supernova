import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _read = RegisterRead(0x00000002, 2);

void main() {
  test('a local connection reports request and response frames', () async {
    final connection = LocalConnection(
      DemoTransport(
        registers: {
          0x00000002: [0x2B, 0x62],
        },
      ),
    );
    addTearDown(connection.close);
    final frames = <CaptureEntry>[];
    connection.frames.listen(frames.add);
    await connection.connect();

    await connection.send(RegisterTarget.ledController, _read);
    await pumpEventQueue();

    expect(frames, hasLength(1));
    expect(
      frames.single.request,
      encodeRequest(RegisterTarget.ledController, _read, serial: 0),
    );
    expect(frames.single.response!.sublist(18, 20), [0x2B, 0x62]);
  });

  test('a timeout is reported as a frame without response', () async {
    final request = encodeRequest(
      RegisterTarget.ledController,
      _read,
      serial: 0,
    );
    final connection = LocalConnection(
      ReplayTransport(
        Capture([
          CaptureEntry(
            timestamp: DateTime.utc(2026),
            request: request,
            response: null,
          ),
        ]),
      ),
    );
    addTearDown(connection.close);
    final frames = <CaptureEntry>[];
    connection.frames.listen(frames.add);
    await connection.connect();

    await expectLater(
      connection.send(RegisterTarget.ledController, _read),
      throwsA(isA<TransportTimeout>()),
    );
    await pumpEventQueue();

    expect(frames.single.response, isNull);
  });

  test('an isolate connection reports frames from its isolate', () async {
    final memory = DemoTransport(
      registers: {
        0x00000002: [0x2B, 0x62],
      },
    );
    await memory.connect();
    final server = await serveLedController(
      (request) => memory.request(request, timeout: const Duration(seconds: 1)),
    );
    addTearDown(server.close);
    final port = server.port;
    final connection = IsolateConnection(
      () => TcpTransport(host: '127.0.0.1', port: port),
    );
    addTearDown(connection.close);
    final frames = <CaptureEntry>[];
    connection.frames.listen(frames.add);
    await connection.connect();

    await connection.send(RegisterTarget.ledController, _read);
    await pumpEventQueue();

    expect(frames, hasLength(1));
    expect(frames.single.response!.sublist(18, 20), [0x2B, 0x62]);
  });

  test('frames before anyone listens are kept', () async {
    final connection = LocalConnection(DemoTransport());
    addTearDown(connection.close);
    await connection.connect();

    await connection.send(RegisterTarget.ledController, _read);

    expect(connection.recentFrames, hasLength(1));
  });

  test('closing during a request does not fail the request', () async {
    final transport = ManualTransport();
    final connection = LocalConnection(transport);
    await connection.connect();

    final response = connection.send(RegisterTarget.ledController, _read);
    await pumpEventQueue();
    connection.close();
    transport.respond();

    expect((await response).ok, isTrue);
  });
}

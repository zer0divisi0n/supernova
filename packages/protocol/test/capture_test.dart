import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _timeout = Duration(seconds: 1);

final _brightness = hex(
  '55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b',
);
final _brightnessOk = hex(
  'aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 54 5a',
);
final _deviceId = hex(
  '55 aa 00 00 fe 00 00 00 00 00 00 00 02 00 00 00 02 00 57 56',
);
final _deviceIdResponse = hex(
  'aa 55 00 05 00 fe 00 00 00 00 00 00 02 00 00 00 02 00 01 27 84 56',
);

Capture _capture() => Capture([
  CaptureEntry(
    timestamp: DateTime.utc(2026, 12, 15, 10),
    request: _brightness,
    response: _brightnessOk,
  ),
  CaptureEntry(
    timestamp: DateTime.utc(2026, 12, 15, 10, 0, 1),
    request: _deviceId,
    response: _deviceIdResponse,
  ),
]);

void main() {
  group('ReplayTransport', () {
    test('answers requests with the captured responses in order', () async {
      final transport = ReplayTransport(_capture());
      await transport.connect();

      expect(
        await transport.request(_brightness, timeout: _timeout),
        _brightnessOk,
      );
      expect(
        await transport.request(_deviceId, timeout: _timeout),
        _deviceIdResponse,
      );
    });

    test('rejects a frame the Capture does not expect', () async {
      final transport = ReplayTransport(_capture());
      await transport.connect();

      expect(
        transport.request(_deviceId, timeout: _timeout),
        throwsA(isA<CaptureMismatch>()),
      );
    });

    test('rejects requests beyond the end of the Capture', () async {
      final transport = ReplayTransport(Capture(const []));
      await transport.connect();

      expect(
        transport.request(_deviceId, timeout: _timeout),
        throwsA(isA<CaptureMismatch>()),
      );
    });

    test('replays a captured timeout', () async {
      final transport = ReplayTransport(
        Capture([
          CaptureEntry(
            timestamp: DateTime.utc(2026),
            request: _deviceId,
            response: null,
          ),
        ]),
      );
      await transport.connect();

      expect(
        transport.request(_deviceId, timeout: _timeout),
        throwsA(isA<TransportTimeout>()),
      );
    });

    test('is closed before connect', () {
      expect(
        ReplayTransport(_capture()).request(_brightness, timeout: _timeout),
        throwsA(isA<TransportClosed>()),
      );
    });
  });

  test('a captured conversation survives JSON and replays the same', () async {
    final capturing = CapturingTransport(ReplayTransport(_capture()));
    await capturing.connect();
    await capturing.request(_brightness, timeout: _timeout);
    await capturing.request(_deviceId, timeout: _timeout);

    final replay = ReplayTransport(
      Capture.fromJson(capturing.capture.toJson()),
    );
    await replay.connect();

    expect(await replay.request(_brightness, timeout: _timeout), _brightnessOk);
    expect(
      await replay.request(_deviceId, timeout: _timeout),
      _deviceIdResponse,
    );
  });

  test('Capture JSON stores frames as readable hex', () {
    expect(
      _capture().toJson(),
      contains(
        '"55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b"',
      ),
    );
  });
}

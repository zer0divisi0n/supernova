import 'dart:typed_data';

import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:test/test.dart';

/// Parses "55 aa 00 …" into bytes.
Uint8List hex(String s) => Uint8List.fromList([
  for (final b in s.trim().split(RegExp(r'\s+'))) int.parse(b, radix: 16),
]);

void main() {
  group('encodeRequest matches the official VX Pro examples', () {
    test('brightness 100 %', () {
      expect(
        encodeRequest(
          RegisterTarget.allReceivingCards,
          RegisterWrite(0x02000001, [0xFF]),
          serial: 0,
        ),
        hex('55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b'),
      );
    });

    test('brightness 0 %', () {
      expect(
        encodeRequest(
          RegisterTarget.allReceivingCards,
          RegisterWrite(0x02000001, [0x00]),
          serial: 0,
        ),
        hex('55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 00 55 5a'),
      );
    });

    test('load preset 1', () {
      expect(
        encodeRequest(
          RegisterTarget.ledController,
          RegisterWrite(0x13510100, [0x00]),
          serial: 0,
        ),
        hex('55 aa 00 00 fe 00 00 00 00 00 01 00 00 01 51 13 01 00 00 ba 56'),
      );
    });

    test('read device ID', () {
      expect(
        encodeRequest(
          RegisterTarget.ledController,
          const RegisterRead(0x00000002, 2),
          serial: 0,
        ),
        hex('55 aa 00 00 fe 00 00 00 00 00 00 00 02 00 00 00 02 00 57 56'),
      );
    });
  });

  test('Codec assigns serial numbers and wraps after 255', () {
    final codec = Codec();
    final serials = [
      for (var i = 0; i < 258; i++)
        codec.encode(
          RegisterTarget.ledController,
          const RegisterRead(0x00000002, 2),
        )[3],
    ];
    expect(serials.take(3), [0, 1, 2]);
    expect(serials.skip(255), [255, 0, 1]);
  });

  group('decodeResponse', () {
    test('official brightness OK response', () {
      final response = decodeResponse(
        hex('aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 54 5a'),
      );
      expect(response.ack, 0);
      expect(response.ok, isTrue);
      expect(response.serial, 0);
      expect(response.register, 0x02000001);
      expect(response.data, isEmpty);
    });

    test('read response carries the data', () {
      // Checksum by hand: 05+fe+02+02+01+27 = 0x12f, + 0x5555 = 0x5684.
      final response = decodeResponse(
        hex(
          'aa 55 00 05 00 fe 00 00 00 00 00 00 02 00 00 00 02 00 01 27 84 56',
        ),
      );
      expect(response.serial, 5);
      expect(response.data, [0x01, 0x27]);
    });

    test('non-zero ack is not ok', () {
      // The official OK response sums to 0x4ff; ack 01 makes 0x500 + 0x5555.
      final response = decodeResponse(
        hex('aa 55 01 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 55 5a'),
      );
      expect(response.ack, 1);
      expect(response.ok, isFalse);
    });

    test('bad checksum is rejected', () {
      expect(
        () => decodeResponse(
          hex('aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 55 5a'),
        ),
        throwsA(
          isA<FrameException>().having(
            (e) => e.reason,
            'reason',
            FrameError.badChecksum,
          ),
        ),
      );
    });

    test('a request header is rejected', () {
      expect(
        () => decodeResponse(
          hex('55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b'),
        ),
        throwsA(
          isA<FrameException>().having(
            (e) => e.reason,
            'reason',
            FrameError.badHeader,
          ),
        ),
      );
    });
  });

  test('ResponseReader cuts frames from a byte stream, skipping noise', () {
    final ok = hex(
      'aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 54 5a',
    );
    final read = hex(
      'aa 55 00 05 00 fe 00 00 00 00 00 00 02 00 00 00 02 00 01 27 84 56',
    );
    final stream = [0x13, 0x37, ...ok, ...read];
    final reader = ResponseReader();

    final frames = [
      ...reader.add(stream.sublist(0, 7)),
      ...reader.add(stream.sublist(7, 30)),
      ...reader.add(stream.sublist(30)),
    ];

    expect(frames, [ok, read]);
  });
}

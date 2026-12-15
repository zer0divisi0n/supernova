import 'package:supernova_core/supernova_core.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

/// Frames of a Device Command, each encoded with serial number 0.
List<List<int>> frames(String id, [Map<String, Object> inputs = const {}]) => [
  for (final step in deviceCommand(id).resolve(inputs))
    encodeRequest(step.target, step.access, serial: 0),
];

List<int> brightnessByte(int percent) =>
    (deviceCommand('setBrightness').resolve({'percent': percent}).single.access
            as RegisterWrite)
        .data;

void main() {
  group('Device Commands produce the official VX Pro frames', () {
    test('setBrightness 100 %', () {
      expect(frames('setBrightness', {'percent': 100}), [
        hex('55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b'),
      ]);
    });

    test('setBrightness 0 %', () {
      expect(frames('setBrightness', {'percent': 0}), [
        hex('55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 00 55 5a'),
      ]);
    });

    test('brightness percent is rounded down like the official table', () {
      expect(brightnessByte(10), [0x19]);
      expect(brightnessByte(50), [0x7F]);
    });

    test('loadPreset 1', () {
      expect(frames('loadPreset', {'number': 1}), [
        hex('55 aa 00 00 fe 00 00 00 00 00 01 00 00 01 51 13 01 00 00 ba 56'),
      ]);
    });

    test('readDeviceId', () {
      expect(frames('readDeviceId'), [
        hex('55 aa 00 00 fe 00 00 00 00 00 00 00 02 00 00 00 02 00 57 56'),
      ]);
    });
  });

  test('loadPreset 10 writes slot index 9', () {
    expect(
      deviceCommand('loadPreset').resolve({'number': 10}).single.access,
      const RegisterWrite(0x13510100, [0x09]),
    );
  });

  test('blackScreen and freeze write FF on, 00 off', () {
    RegisterAccess access(String id, bool on) =>
        deviceCommand(id).resolve({'on': on}).single.access;

    expect(
      access('blackScreen', true),
      const RegisterWrite(0x02000100, [0xFF]),
    );
    expect(access('blackScreen', false), const RegisterWrite(0x02000100, [0]));
    expect(access('freeze', true), const RegisterWrite(0x02000102, [0xFF]));
  });

  test('testPattern writes the chosen pattern', () {
    expect(
      deviceCommand('testPattern').resolve({'pattern': 0x05}).single.access,
      const RegisterWrite(0x02000101, [0x05]),
    );
  });

  test(
    'endTestPattern unfreezes, resets the pattern and shows the picture',
    () {
      expect(
        [
          for (final step in deviceCommand('endTestPattern').resolve({}))
            step.access,
        ],
        const [
          RegisterWrite(0x02000102, [0x00]),
          RegisterWrite(0x02000101, [0x01]),
          RegisterWrite(0x02000101, [0x00]),
          RegisterWrite(0x02000100, [0x00]),
        ],
      );
    },
  );

  group('invalid inputs are rejected', () {
    test('out of range', () {
      expect(
        () => deviceCommand('setBrightness').resolve({'percent': 101}),
        throwsA(isA<InvalidInput>()),
      );
      expect(
        () => deviceCommand('loadPreset').resolve({'number': 0}),
        throwsA(isA<InvalidInput>()),
      );
    });

    test('missing or of the wrong type', () {
      expect(
        () => deviceCommand('setBrightness').resolve({}),
        throwsA(isA<InvalidInput>()),
      );
      expect(
        () => deviceCommand('blackScreen').resolve({'on': 1}),
        throwsA(isA<InvalidInput>()),
      );
    });

    test('a choice that is not offered', () {
      expect(
        () => deviceCommand('testPattern').resolve({'pattern': 0x01}),
        throwsA(isA<InvalidInput>()),
      );
    });
  });

  test('every Command id is unique', () {
    final ids = [for (final command in catalog) command.id];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('every App action has exactly one App Command', () {
    expect([
      for (final command in catalog.whereType<AppCommand>()) command.action,
    ], unorderedEquals(AppAction.values));
  });

  test('an integer parameter needs a range', () {
    expect(
      () => IntegerParameter('x', min: 5, max: 5),
      throwsA(isA<AssertionError>()),
    );
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:riverpod/riverpod.dart';
import 'package:supernova_core/supernova_core.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:test/test.dart';

/// Lets deferred log updates land.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

/// A store whose saves always fail.
final class _FailingSave implements ProjectStore {
  @override
  String? get content => null;

  @override
  Future<void> save(String json) async =>
      throw const FileSystemException('locked');

  @override
  Future<void> setAside() async {}
}

void main() {
  group('log', () {
    test('keeps the newest entries up to its limit', () async {
      final container = ProviderContainer.test();
      final log = container.read(logProvider.notifier);

      for (var i = 0; i < logLimit + 5; i++) {
        log.info('test', 'entry $i');
      }
      await _settle();

      final entries = container.read(logProvider);
      expect(entries, hasLength(logLimit));
      expect(entries.first.message, 'entry 5');
      expect(entries.last.message, 'entry ${logLimit + 4}');
    });

    test('exports JSON Lines', () async {
      final container = ProviderContainer.test();
      container
          .read(logProvider.notifier)
          .error('connection', 'lost', error: StateError('boom'));
      await _settle();

      final line = jsonDecode(
        exportLog(container.read(logProvider)).trim(),
      ) as Map<String, Object?>;
      expect(line['level'], 'error');
      expect(line['source'], 'connection');
      expect(line['message'], 'lost');
      expect(line['error'], contains('boom'));
    });

    test('a file sink appends one line per entry', () async {
      final dir = Directory.systemTemp.createTempSync('log');
      addTearDown(() => dir.deleteSync(recursive: true));
      final sink = FileLogSink(File('${dir.path}/supernova.log'));
      final container = ProviderContainer.test(
        overrides: [logSinkProvider.overrideWithValue(sink)],
      );

      container.read(logProvider.notifier)
        ..info('a', 'one')
        ..warning('b', 'two');

      final lines = File('${dir.path}/supernova.log').readAsLinesSync();
      expect(lines, hasLength(2));
      expect(jsonDecode(lines.last), containsPair('message', 'two'));
    });

    test('connection changes are logged', () async {
      final container = ProviderContainer.test();
      await container
          .read(ledControllerConnectionProvider(demoLedController.id).notifier)
          .connect();
      await _settle();

      expect([
        for (final e in container.read(logProvider)) e.message,
      ], contains('Connected'));
    });

    test('a failed save is logged as an error', () async {
      final container = ProviderContainer.test(
        overrides: [projectStoreProvider.overrideWithValue(_FailingSave())],
      );
      container
          .read(projectProvider.notifier)
          .changeSettings(
            const ProjectSettings(language: 'de', darkTheme: true),
          );
      await container.read(projectProvider.notifier).saved;
      await _settle();

      expect(
        container.read(logProvider).where((e) => e.level == LogLevel.error),
        isNotEmpty,
      );
    });
  });

  test('frames are kept per LED Controller and replay as a Capture', () async {
    final container = ProviderContainer.test();
    final id = demoLedController.id;
    container.listen(framesProvider(id), (_, _) {});
    final connection = container.read(
      ledControllerConnectionProvider(id).notifier,
    );
    await connection.connect();
    const read = RegisterRead(0x00000002, 2);

    final live = await connection.send(RegisterTarget.ledController, read);
    await _settle();

    final capture = Capture.fromJson(
      Capture(container.read(framesProvider(id))).toJson(),
    );
    final replay = ReplayTransport(capture);
    await replay.connect();
    final replayed = await replay.request(
      encodeRequest(RegisterTarget.ledController, read, serial: 0),
      timeout: const Duration(seconds: 1),
    );
    expect(decodeResponse(replayed).data, live.data);
  });

  test('frames from before the debug view are kept', () async {
    final container = ProviderContainer.test();
    final id = demoLedController.id;
    final connection = container.read(
      ledControllerConnectionProvider(id).notifier,
    );
    await connection.connect();
    await connection.send(
      RegisterTarget.ledController,
      const RegisterRead(0x00000002, 2),
    );

    expect(container.read(framesProvider(id)), hasLength(1));
  });

  test('the log file rotates while writing', () {
    final dir = Directory.systemTemp.createTempSync('log');
    addTearDown(() => dir.deleteSync(recursive: true));
    final sink = FileLogSink(File('${dir.path}/supernova.log'), maxBytes: 300);
    final entry = (
      time: DateTime.utc(2026),
      level: LogLevel.info,
      source: 'test',
      message: 'x' * 100,
      error: null,
    );

    for (var i = 0; i < 10; i++) {
      sink.write(entry);
    }

    expect(File('${dir.path}/supernova.log').lengthSync(), lessThan(600));
    expect(File('${dir.path}/supernova.log.old').existsSync(), isTrue);
  });
}

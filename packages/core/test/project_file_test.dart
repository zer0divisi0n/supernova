import 'dart:io';

import 'package:supernova_core/supernova_core.dart';
import 'package:test/test.dart';

void main() {
  test('the v1 sample file loads', () {
    final project = decodeProject(
      File('test/fixtures/project_v1.json').readAsStringSync(),
    );

    expect(
      project.settings,
      const ProjectSettings(language: 'de', darkTheme: false),
    );
    expect(project.ledControllers.single.name, 'Stage left');
    expect(
      project.ledControllers.single.endpoint,
      const TcpEndpoint('192.168.0.10', 5200),
    );
  });

  test('a Project survives encode and decode', () {
    final project = (
      settings: const ProjectSettings(language: 'en', darkTheme: true),
      ledControllers: [
        (
          id: 'tcp-vx.local-15200',
          name: 'FOH',
          endpoint: const TcpEndpoint('vx.local', 15200),
        ),
      ],
    );

    final decoded = decodeProject(encodeProject(project));

    expect(decoded.settings, project.settings);
    expect(decoded.ledControllers.single.id, 'tcp-vx.local-15200');
    expect(decoded.ledControllers.single.name, 'FOH');
    expect(
      decoded.ledControllers.single.endpoint,
      project.ledControllers.single.endpoint,
    );
  });

  test('the update setting is saved; older files read it as off', () {
    final project = decodeProject(
      encodeProject((
        ledControllers: const [],
        settings: const ProjectSettings(checkForUpdates: true),
      )),
    );
    expect(project.settings.checkForUpdates, isTrue);

    final older = decodeProject(
      File('test/fixtures/project_v1.json').readAsStringSync(),
    );
    expect(older.settings.checkForUpdates, isFalse);
  });

  test('a file from a newer app version is refused', () {
    expect(
      () => decodeProject('{"schemaVersion": 99}'),
      throwsA(isA<ProjectTooNew>().having((e) => e.version, 'version', 99)),
    );
  });

  test('broken files are reported', () {
    for (final json in [
      '{',
      '[]',
      '{"settings": {}}',
      '{"schemaVersion": 1, "ledControllers": [{"name": 1}]}',
    ]) {
      expect(() => decodeProject(json), throwsFormatException, reason: json);
    }
  });

  test('schema versions start at 1', () {
    expect(() => decodeProject('{"schemaVersion": 0}'), throwsFormatException);
  });
}

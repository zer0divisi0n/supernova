// The Project file (#52): versioned JSON. Each schema version has a sample
// file in test/fixtures; a newer version gets a migration from the one
// before and its own sample. A new kind of entry (e.g. a USB endpoint)
// needs a new schema version: older apps then refuse the file instead of
// treating it as broken.
import 'dart:convert';

import 'model.dart';
import 'screen_layout.dart';

/// Schema version this app writes.
const projectSchemaVersion = 1;

/// App settings kept in the Project. The Level is not saved: the app always
/// starts in Basic (#32).
typedef ProjectSettings = ({String language, bool darkTheme});

/// What is saved: the LED Controllers added by the user (the demo is
/// built in) and the settings.
typedef Project = ({
  List<LedController> ledControllers,
  ProjectSettings settings,
});

const Project emptyProject = (
  ledControllers: [],
  settings: (language: 'en', darkTheme: true),
);

/// The file was written by a newer app version; it must not be overwritten.
final class ProjectTooNew implements Exception {
  const ProjectTooNew(this.version);

  final int version;

  @override
  String toString() => 'ProjectTooNew: schema version $version';
}

/// Upgrades a decoded file from version `key` to `key + 1`.
const _migrations =
    <int, Map<String, Object?> Function(Map<String, Object?>)>{};

String encodeProject(Project project) =>
    const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': projectSchemaVersion,
      'settings': {
        'language': project.settings.language,
        'darkTheme': project.settings.darkTheme,
      },
      'ledControllers': [
        for (final ledController in project.ledControllers)
          {
            'name': ledController.name,
            'endpoint': switch (ledController.endpoint) {
              TcpEndpoint(:final host, :final port) => {
                'kind': 'tcp',
                'host': host,
                'port': port,
              },
              DemoEndpoint() => throw ArgumentError(
                'The demo LED Controller is built in, not saved',
              ),
            },
          },
      ],
    });

/// Throws [ProjectTooNew] for a newer schema version and
/// [FormatException] for anything that is not a valid Project file.
Project decodeProject(String json) {
  try {
    var map = jsonDecode(json) as Map<String, Object?>;
    final version = map['schemaVersion'] as int;
    if (version > projectSchemaVersion) throw ProjectTooNew(version);
    if (version < 1) throw FormatException('Schema version $version');
    for (var v = version; v < projectSchemaVersion; v++) {
      map = _migrations[v]!(map);
    }
    final settings = map['settings'] as Map<String, Object?>;
    return (
      settings: (
        language: settings['language'] as String,
        darkTheme: settings['darkTheme'] as bool,
      ),
      ledControllers: [
        for (final entry in (map['ledControllers'] as List).cast<Map>())
          _ledController(entry),
      ],
    );
  } on ProjectTooNew {
    rethrow;
  } on FormatException {
    rethrow;
  } on Object catch (error) {
    // Wrong types, missing fields: all mean a broken file.
    throw FormatException('Not a Project file: $error');
  }
}

LedController _ledController(Map<dynamic, dynamic> entry) {
  final endpoint = entry['endpoint'] as Map;
  if (endpoint['kind'] != 'tcp') {
    throw FormatException('Unknown endpoint kind ${endpoint['kind']}');
  }
  final tcp = TcpEndpoint(endpoint['host'] as String, endpoint['port'] as int);
  return (
    id: ledControllerIdOf(tcp),
    name: entry['name'] as String,
    endpoint: tcp,
  );
}

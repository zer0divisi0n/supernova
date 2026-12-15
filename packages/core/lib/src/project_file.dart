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
/// starts in Basic (#32). New optional settings need no schema version: older
/// apps ignore them, newer ones read a missing one as its default.
final class ProjectSettings {
  const ProjectSettings({
    this.language = 'en',
    this.darkTheme = true,
    this.checkForUpdates = false,
  });

  final String language;
  final bool darkTheme;

  /// Opt-in: the update check contacts GitHub (#55).
  final bool checkForUpdates;

  ProjectSettings copyWith({
    String? language,
    bool? darkTheme,
    bool? checkForUpdates,
  }) => ProjectSettings(
    language: language ?? this.language,
    darkTheme: darkTheme ?? this.darkTheme,
    checkForUpdates: checkForUpdates ?? this.checkForUpdates,
  );

  @override
  bool operator ==(Object other) =>
      other is ProjectSettings &&
      other.language == language &&
      other.darkTheme == darkTheme &&
      other.checkForUpdates == checkForUpdates;

  @override
  int get hashCode => Object.hash(language, darkTheme, checkForUpdates);

  @override
  String toString() =>
      'ProjectSettings($language, dark: $darkTheme, '
      'updates: $checkForUpdates)';
}

/// What is saved: the LED Controllers added by the user (the demo is
/// built in) and the settings.
typedef Project = ({
  List<LedController> ledControllers,
  ProjectSettings settings,
});

const Project emptyProject = (ledControllers: [], settings: ProjectSettings());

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
        'checkForUpdates': project.settings.checkForUpdates,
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
      settings: ProjectSettings(
        language: settings['language'] as String,
        darkTheme: settings['darkTheme'] as bool,
        checkForUpdates: settings['checkForUpdates'] as bool? ?? false,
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

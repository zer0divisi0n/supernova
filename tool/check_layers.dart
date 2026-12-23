// Layer boundaries (#47): UI (app) → logic (core) → communication (protocol).
// Checks what each package may declare in its pubspec; the analyzer error
// `depend_on_referenced_packages` makes sure it imports nothing else.
// `dart:` imports escape that lint, so pure packages are scanned for dart:ui.
//
// Run from the workspace root: dart run tool/check_layers.dart
import 'dart:io';

import 'package:yaml/yaml.dart';

const _lints = {'lints', 'test'};

/// Pure Dart packages may only use what is listed here. A new dependency is a
/// deliberate decision: add it here in the same change.
const _allowed = {
  'supernova_protocol': {..._lints, 'fake_async'},
  'supernova_core': {
    ..._lints,
    'fake_async',
    'supernova_protocol',
    'riverpod',
    'riverpod_annotation',
    'riverpod_generator',
    'build_runner',
    'crypto',
  },
};

/// The app may use any Flutter package, but must go through core.
const _forbidden = {
  'supernova': {'supernova_protocol'},
};

final _dartUiImport = RegExp(
  r'''^\s*(import|export)\s+['"]dart:ui''',
  multiLine: true,
);

/// Returns one message per dependency a package must not declare.
List<String> checkDependencies(Map<String, Map<dynamic, dynamic>> pubspecs) => [
  for (final MapEntry(key: package, value: pubspec) in pubspecs.entries)
    for (final section in ['dependencies', 'dev_dependencies'])
      for (final dependency in (pubspec[section] as Map?)?.keys ?? const [])
        if (!_mayDepend(package, dependency))
          '$package must not depend on $dependency',
];

bool _mayDepend(String package, Object? dependency) =>
    _allowed[package]?.contains(dependency) ??
    !(_forbidden[package]?.contains(dependency) ?? false);

/// Returns one message per source file of a pure package that imports
/// dart:ui; [files] maps paths to file contents.
List<String> checkSources(String package, Map<String, String> files) => [
  if (_allowed.containsKey(package))
    for (final MapEntry(key: path, value: source) in files.entries)
      if (_dartUiImport.hasMatch(source))
        '$package: $path must not import dart:ui',
];

void main() {
  final root = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
  final violations = <String>[];
  final pubspecs = <String, YamlMap>{};
  for (final dir in (root['workspace'] as YamlList).cast<String>()) {
    final pubspec =
        loadYaml(File('$dir/pubspec.yaml').readAsStringSync()) as YamlMap;
    final package = pubspec['name'] as String;
    pubspecs[package] = pubspec;
    violations.addAll(
      checkSources(package, {
        for (final sub in ['lib', 'test', 'bin'])
          if (Directory('$dir/$sub').existsSync())
            for (final file in Directory('$dir/$sub').listSync(recursive: true))
              if (file is File && file.path.endsWith('.dart'))
                file.path: file.readAsStringSync(),
      }),
    );
  }
  violations.addAll(checkDependencies(pubspecs));
  violations.forEach(stderr.writeln);
  if (violations.isNotEmpty) exit(1);
  stdout.writeln('Layer boundaries OK.');
}

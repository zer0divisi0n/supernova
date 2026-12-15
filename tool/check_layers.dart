// Layer boundaries (#47): UI → logic (core) → communication (protocol).
// Checks what each package may declare in its pubspec; the analyzer error
// `depend_on_referenced_packages` makes sure it imports nothing else.
//
// Run from the workspace root: dart run tool/check_layers.dart
import 'dart:io';

import 'package:yaml/yaml.dart';

const _forbidden = {
  'supernova_protocol': {
    'flutter',
    'flutter_test',
    'forui',
    'riverpod',
    'riverpod_annotation',
    'flutter_riverpod',
    'supernova_core',
    'supernova',
  },
  'supernova_core': {
    'flutter',
    'flutter_test',
    'forui',
    'flutter_riverpod',
    'supernova',
  },
};

/// Returns one message per forbidden dependency, keyed by package name.
List<String> checkLayers(Map<String, Map<dynamic, dynamic>> pubspecs) => [
  for (final MapEntry(key: package, value: pubspec) in pubspecs.entries)
    for (final section in ['dependencies', 'dev_dependencies'])
      for (final dependency in (pubspec[section] as Map?)?.keys ?? const [])
        if (_forbidden[package]?.contains(dependency) ?? false)
          '$package must not depend on $dependency',
];

void main() {
  final pubspecs = {
    for (final path in [
      'packages/protocol/pubspec.yaml',
      'packages/core/pubspec.yaml',
    ])
      if (loadYaml(File(path).readAsStringSync()) case final YamlMap pubspec)
        pubspec['name'] as String: pubspec,
  };
  final violations = checkLayers(pubspecs);
  violations.forEach(stderr.writeln);
  if (violations.isNotEmpty) exit(1);
  stdout.writeln('Layer boundaries OK.');
}

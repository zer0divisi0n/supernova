import 'package:test/test.dart';

import '../tool/check_layers.dart';

void main() {
  group('checkDependencies', () {
    test('allowed dependencies pass', () {
      expect(
        checkDependencies({
          'supernova_protocol': {
            'dev_dependencies': {'test': '^1.0.0'},
          },
          'supernova_core': {
            'dependencies': {'riverpod': '^3.0.0', 'supernova_protocol': 'any'},
          },
          'supernova': {
            'dependencies': {'supernova_core': 'any', 'go_router': '^17.0.0'},
          },
        }),
        isEmpty,
      );
    });

    test('Flutter in core is a violation', () {
      expect(
        checkDependencies({
          'supernova_core': {
            'dependencies': {
              'flutter': {'sdk': 'flutter'},
            },
          },
        }),
        ['supernova_core must not depend on flutter'],
      );
    });

    test('a package not on the allowlist of core is a violation', () {
      expect(
        checkDependencies({
          'supernova_core': {
            'dependencies': {'go_router': '^17.0.0'},
          },
        }),
        ['supernova_core must not depend on go_router'],
      );
    });

    test(
      'Riverpod or core in protocol is a violation, also as dev dependency',
      () {
        expect(
          checkDependencies({
            'supernova_protocol': {
              'dependencies': {'supernova_core': 'any'},
              'dev_dependencies': {'riverpod': '^3.0.0'},
            },
          }),
          [
            'supernova_protocol must not depend on supernova_core',
            'supernova_protocol must not depend on riverpod',
          ],
        );
      },
    );

    test('the app skipping core to reach protocol is a violation', () {
      expect(
        checkDependencies({
          'supernova': {
            'dependencies': {'supernova_protocol': 'any'},
          },
        }),
        ['supernova must not depend on supernova_protocol'],
      );
    });
  });

  group('checkSources', () {
    test('dart:ui in a pure package is a violation', () {
      expect(
        checkSources('supernova_core', {
          'lib/a.dart': "import 'dart:async';\n",
          'lib/b.dart': "import 'dart:ui' show Color;\n",
        }),
        ['supernova_core: lib/b.dart must not import dart:ui'],
      );
    });

    test('dart:ui in the app is allowed', () {
      expect(
        checkSources('supernova', {'lib/a.dart': "import 'dart:ui';\n"}),
        isEmpty,
      );
    });
  });
}

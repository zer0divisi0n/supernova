import 'package:test/test.dart';

import '../tool/check_layers.dart';

void main() {
  test('allowed dependencies pass', () {
    expect(
      checkLayers({
        'supernova_protocol': {'dev_dependencies': {'test': '^1.0.0'}},
        'supernova_core': {
          'dependencies': {'riverpod': '^3.0.0', 'supernova_protocol': 'any'},
        },
      }),
      isEmpty,
    );
  });

  test('Flutter in core is a violation', () {
    expect(
      checkLayers({
        'supernova_core': {
          'dependencies': {'flutter': {'sdk': 'flutter'}},
        },
      }),
      ['supernova_core must not depend on flutter'],
    );
  });

  test('Riverpod or core in protocol is a violation, also as dev dependency',
      () {
    expect(
      checkLayers({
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
  });
}

import 'dart:io';

import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

void main() {
  test('the example mock file is valid', () {
    final configs = parseMockConfig(
      File('mocks/example.json').readAsStringSync(),
    );

    expect(configs.map((c) => c.port), [5200, 5201, 5202]);
  });
}

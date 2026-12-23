// Mock LED Controllers on TCP, for development without hardware (#62).
//
//   dart run supernova_protocol:mock_led_controller
//       One VX1000 Pro on 127.0.0.1:5200.
//   dart run supernova_protocol:mock_led_controller --config mocks/example.json
//       Every LED Controller of the file on its own port.
//   Options: --address 0.0.0.0 (reachable from other devices), --port 5200
//   (without --config).
//
// The mocks mirror our assumptions about the protocol; they do not replace
// the hardware check (#2).
import 'dart:io';
import 'dart:typed_data';

import 'package:supernova_protocol/testing.dart';

Future<void> main(List<String> args) async {
  final options = {
    for (var i = 0; i + 1 < args.length; i += 2)
      args[i].replaceFirst('--', ''): args[i + 1],
  };
  final address = InternetAddress.tryParse(options['address'] ?? '127.0.0.1');
  final port = int.tryParse(options['port'] ?? '5200');
  final List<MockLedControllerConfig> configs;
  try {
    configs = switch (options['config']) {
      final path? => parseMockConfig(File(path).readAsStringSync()),
      null => parseMockConfig(
        '{"ledControllers": [{"name": "VX1000 Pro", "port": ${port ?? 0}}]}',
      ),
    };
  } on Object catch (error) {
    stderr.writeln('Cannot use the configuration: $error');
    exitCode = 64;
    return;
  }
  if (address == null || port == null) {
    stderr.writeln(
      'Usage: mock_led_controller [--config <file>] [--port 5200] '
      '[--address 127.0.0.1]',
    );
    exitCode = 64;
    return;
  }

  for (final config in configs) {
    final mock = MockLedController(config);
    final server = await serveLedController(
      (request) async {
        final response = await mock.respond(request);
        stdout.writeln(
          '${config.name} > ${_hex(request)}\n'
          '${config.name} < ${response == null ? '(no answer)' : _hex(response)}',
        );
        return response;
      },
      address: address,
      port: config.port,
    );
    stdout.writeln(
      'Mock "${config.name}" on ${server.address.address}:${server.port}',
    );
  }
  stdout.writeln('Ctrl-C to stop.');
}

String _hex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

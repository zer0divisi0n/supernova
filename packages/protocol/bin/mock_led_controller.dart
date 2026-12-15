// A mock LED Controller on TCP, for development without hardware.
//
//   dart run supernova_protocol:mock_led_controller [--port 5200]
//       [--address 127.0.0.1] [--delay-ms 0]
//
// Answers register frames like the frame layout in CLAUDE.md expects:
// writes are kept, reads return them, unknown registers read as zeros.
// It only mirrors our own assumptions about the protocol; it does not
// replace the hardware check (#2).
import 'dart:io';
import 'dart:typed_data';

import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';

Future<void> main(List<String> args) async {
  final options = {
    for (var i = 0; i + 1 < args.length; i += 2)
      args[i].replaceFirst('--', ''): args[i + 1],
  };
  final port = int.tryParse(options['port'] ?? '5200');
  final delay = int.tryParse(options['delay-ms'] ?? '0');
  final address = InternetAddress.tryParse(options['address'] ?? '127.0.0.1');
  if (port == null || delay == null || address == null) {
    stderr.writeln(
      'Usage: mock_led_controller [--port 5200] [--address 127.0.0.1] '
      '[--delay-ms 0]',
    );
    exitCode = 64;
    return;
  }

  // Made-up values; the real ones come from the hardware check.
  final memory = DemoTransport(
    registers: {
      0x00000002: [0x2B, 0x62], // family ID: VX1000 Pro (after NovaMac)
      0x02000001: [0xFF], // brightness 100 %
    },
  );
  await memory.connect();

  final server = await serveLedController(
    (request) async {
      if (delay > 0) await Future<void>.delayed(Duration(milliseconds: delay));
      final response = await memory.request(
        request,
        timeout: const Duration(seconds: 1),
      );
      stdout.writeln('> ${_hex(request)}\n< ${_hex(response)}');
      return response;
    },
    address: address,
    port: port,
  );
  stdout.writeln(
    'Mock LED Controller on ${server.address.address}:${server.port}. '
    'Ctrl-C to stop.',
  );
}

String _hex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

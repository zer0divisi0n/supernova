// Hardware check (#2) against a real LED Controller.
//
//   dart run supernova_core:hardware_check --host 192.168.0.10
//       Reads the device ID over TCP 5200 and 15200. Read only.
//   dart run supernova_core:hardware_check --host 192.168.0.10 --port 5200 \
//       --write-brightness 50
//       Snapshot, write, read back, restore. Asks to type WRITE first.
//
// Every conversation is saved as a Capture in --out (default: captures).
import 'dart:io';

import 'package:supernova_core/hardware_check.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

const _ports = [5200, 15200];

Future<void> main(List<String> args) async {
  final options = _parse(args);
  final host = options['host'];
  if (host == null) {
    stderr.writeln(
      'Usage: hardware_check --host <ip> [--port <port> '
      '--write-brightness <percent>] [--out <dir>]',
    );
    exitCode = 64;
    return;
  }
  final out = Directory(options['out'] ?? 'captures')
    ..createSync(recursive: true);
  final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
    RegExp('[:.]'),
    '-',
  );

  final brightness = options['write-brightness'];
  if (brightness == null) {
    for (final port in _ports) {
      final probe = await probePort(host, port);
      stdout.writeln(
        probe.deviceId != null
            ? 'Port $port: device ID ${_hex(probe.deviceId!)}'
            : 'Port $port: no answer (${probe.error})',
      );
      _save(out, '$stamp-read-$port', probe.capture);
    }
    return;
  }

  final port = int.tryParse(options['port'] ?? '');
  final percent = int.tryParse(brightness);
  if (port == null || percent == null || percent < 0 || percent > 100) {
    stderr.writeln('--write-brightness needs --port and a percent 0-100.');
    exitCode = 64;
    return;
  }
  stdout.write(
    'This writes brightness $percent % to every Receiving Card of '
    '$host:$port and restores the previous value. Type WRITE to continue: ',
  );
  if (stdin.readLineSync()?.trim() != 'WRITE') {
    stdout.writeln('Cancelled; nothing was written.');
    return;
  }
  final check = await checkBrightness(host, port, percent: percent);
  stdout
    ..writeln('Snapshot:    ${_hexOrDash(check.snapshot)}')
    ..writeln('After write: ${_hexOrDash(check.afterWrite)}')
    ..writeln('Restored:    ${_hexOrDash(check.restored)}');
  if (check.error != null) stdout.writeln('Stopped: ${check.error}');
  _save(out, '$stamp-brightness-$port', check.capture);
}

/// `--name value` pairs.
Map<String, String> _parse(List<String> args) => {
  for (var i = 0; i + 1 < args.length; i++)
    if (args[i].startsWith('--')) args[i].substring(2): args[++i],
};

void _save(Directory out, String name, Capture capture) {
  final file = File('${out.path}/$name.json')
    ..writeAsStringSync(capture.toJson());
  stdout.writeln('  Capture: ${file.path}');
}

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

String _hexOrDash(List<int>? bytes) => bytes == null ? '-' : _hex(bytes);

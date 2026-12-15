// Hardware check (#2) against a real LED Controller.
//
//   dart run supernova_core:hardware_check --host 192.168.0.10
//       Reads the device ID over TCP 5200 and 15200. Read only.
//   dart run supernova_core:hardware_check --host 192.168.0.10 --port 5200 \
//       --write-brightness 50
//       Snapshot, write, read back, restore. Asks to type WRITE first.
//
// Every conversation is saved as a Capture in --out (default: captures,
// ignored by git; copy the ones worth keeping into test data).
import 'dart:io';

import 'package:supernova_core/hardware_check.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

const _ports = [5200, 15200];
const _flags = {'host', 'port', 'write-brightness', 'out'};
const _usage =
    'Usage: hardware_check --host <ip> '
    '[--port <port> --write-brightness <percent>] [--out <dir>]';

Future<void> main(List<String> args) async {
  final options = _parse(args);
  final host = options?['host'];
  if (options == null || host == null) {
    _fail(_usage);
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
    var answered = false;
    for (final port in _ports) {
      final probe = await probePort(host, port);
      answered |= probe.deviceId != null;
      stdout.writeln(
        probe.deviceId != null
            ? 'Port $port: device ID ${_hex(probe.deviceId!)}'
            : 'Port $port: no answer (${probe.error})',
      );
      _save(out, '$stamp-read-$port', probe.capture);
    }
    if (!answered) exitCode = 1;
    return;
  }

  final port = int.tryParse(options['port'] ?? '');
  final percent = int.tryParse(brightness);
  if (port == null || port < 1 || port > 65535) {
    _fail('--write-brightness needs --port 1-65535.');
    return;
  }
  if (percent == null || percent < 0 || percent > 100) {
    _fail('--write-brightness needs a percent 0-100.');
    return;
  }
  stdout.write(
    'This reads the brightness of the first Receiving Card, writes $percent % '
    'to every Receiving Card of $host:$port and then writes the value read '
    'back to every Receiving Card. Type WRITE to continue: ',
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
  _save(out, '$stamp-brightness-$port', check.capture);
  if (check.error != null) {
    stdout.writeln('Stopped: ${check.error}');
    exitCode = 1;
  }
  if (check.written && check.restored == null) {
    stderr.writeln(
      'WARNING: the brightness may be left at $percent %. Restore it by hand'
      '${check.snapshot == null ? '' : ' to ${_hex(check.snapshot!)} (hex)'}.',
    );
    exitCode = 2;
  }
}

/// `--name value` pairs; null if a flag is unknown or has no value.
Map<String, String>? _parse(List<String> args) {
  final options = <String, String>{};
  for (var i = 0; i < args.length; i += 2) {
    final flag = args[i];
    if (!flag.startsWith('--') || !_flags.contains(flag.substring(2))) {
      return null;
    }
    if (i + 1 >= args.length || args[i + 1].startsWith('--')) return null;
    options[flag.substring(2)] = args[i + 1];
  }
  return options;
}

void _fail(String message) {
  stderr.writeln(message);
  exitCode = 64;
}

void _save(Directory out, String name, Capture capture) {
  final file = File('${out.path}/$name.json')
    ..writeAsStringSync(capture.toJson());
  stdout.writeln('  Capture: ${file.path}');
}

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

String _hexOrDash(List<int>? bytes) => bytes == null ? '-' : _hex(bytes);

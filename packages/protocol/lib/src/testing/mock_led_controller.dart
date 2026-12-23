// A configurable mock LED Controller (#62). It mirrors our assumptions about
// the protocol; Captures from real hardware (#2) stay the reference.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../codec.dart';
import '../demo_transport.dart';
import '../register.dart';

const _familyIdRegister = 0x00000002;
const _hardwareIdRegister = 0x00000000;

/// One mock LED Controller from a configuration file.
final class MockLedControllerConfig {
  const MockLedControllerConfig({
    required this.name,
    required this.port,
    required this.registers,
    this.receivingCards = const [],
    this.delay = Duration.zero,
    this.noAnswer = 0,
    this.rejectWrites = false,
  });

  final String name;
  final int port;

  /// Register values, including family and hardware ID.
  final Map<int, List<int>> registers;

  /// Receiving Cards per Output (index = Output).
  final List<int> receivingCards;
  final Duration delay;

  /// Share of requests (0–1) that get no answer.
  final double noAnswer;
  final bool rejectWrites;
}

/// Parses a mock configuration:
/// `{"ledControllers": [{"name", "port", "familyId", "hardwareId",
/// "receivingCards", "registers", "faults": {"delayMs", "noAnswer",
/// "rejectWrites"}}]}`. IDs and values are hex. Throws [FormatException].
List<MockLedControllerConfig> parseMockConfig(String json) {
  try {
    final entries = ((jsonDecode(json) as Map)['ledControllers'] as List)
        .cast<Map>();
    final configs = [for (final entry in entries) _parse(entry)];
    final ports = configs.map((c) => c.port).toSet();
    if (ports.length != configs.length) {
      throw const FormatException('Two LED Controllers on the same port');
    }
    return configs;
  } on FormatException {
    rethrow;
  } on Object catch (error) {
    throw FormatException('Not a mock configuration: $error');
  }
}

MockLedControllerConfig _parse(Map<dynamic, dynamic> entry) {
  final port = entry['port'] as int;
  if (port < 1 || port > 65535) throw FormatException('Port $port');
  final faults = (entry['faults'] as Map?) ?? const {};
  final noAnswer = (faults['noAnswer'] as num?)?.toDouble() ?? 0;
  if (noAnswer < 0 || noAnswer > 1) throw FormatException('noAnswer $noAnswer');
  return MockLedControllerConfig(
    name: entry['name'] as String,
    port: port,
    registers: {
      // Defaults to a VX1000 Pro (family ID after NovaMac).
      _familyIdRegister: _id(entry['familyId'] as String? ?? '622B'),
      _hardwareIdRegister: _id(entry['hardwareId'] as String? ?? '0000'),
      for (final MapEntry(:key, :value)
          in ((entry['registers'] as Map?) ?? const {}).entries)
        int.parse(key as String, radix: 16): _bytes(value as String),
    },
    receivingCards: [
      for (final count in (entry['receivingCards'] as List?) ?? const [])
        count as int,
    ],
    delay: Duration(milliseconds: (faults['delayMs'] as int?) ?? 0),
    noAnswer: noAnswer,
    rejectWrites: (faults['rejectWrites'] as bool?) ?? false,
  );
}

/// A 16-bit ID like "622B" as little-endian bytes.
List<int> _id(String hex) {
  if (!RegExp(r'^[0-9a-fA-F]{4}$').hasMatch(hex)) {
    throw FormatException('ID $hex');
  }
  final id = int.parse(hex, radix: 16);
  return [id & 0xFF, id >> 8];
}

/// "7F" or "01 27" as bytes.
List<int> _bytes(String hex) => [
  for (final byte in hex.split(' '))
    if (byte.isNotEmpty) int.parse(byte, radix: 16),
];

/// Answers request frames like an LED Controller described by [config].
final class MockLedController {
  MockLedController(this.config, {Random? random})
    : _random = random ?? Random(),
      _memory = DemoTransport(registers: config.registers) {
    _memory.connect();
  }

  final MockLedControllerConfig config;
  final Random _random;
  final DemoTransport _memory;

  /// The response to [request], or null when the mock does not answer.
  Future<Uint8List?> respond(Uint8List request) async {
    if (config.delay > Duration.zero) await Future<void>.delayed(config.delay);
    if (config.noAnswer > 0 && _random.nextDouble() < config.noAnswer) {
      return null;
    }
    final decoded = decodeRequest(request);
    if (!_exists(decoded.target)) return null;
    if (config.rejectWrites && decoded.access is RegisterWrite) {
      return encodeResponse(decoded, ack: 0x01);
    }
    return _memory.request(request, timeout: const Duration(seconds: 1));
  }

  /// A request to one Receiving Card is answered only if that card exists;
  /// broadcasts and requests to the Sending Card always are.
  bool _exists(RegisterTarget target) {
    if (target.deviceType != 0x01) return true;
    if (target.output == 0xFF || target.card == 0xFFFF) return true;
    return target.output < config.receivingCards.length &&
        target.card < config.receivingCards[target.output];
  }
}

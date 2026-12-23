import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'bytes.dart';
import 'transport.dart';

/// One request frame and its response; `null` response means a timeout.
final class CaptureEntry {
  const CaptureEntry({
    required this.timestamp,
    required this.request,
    required this.response,
  });

  final DateTime timestamp;
  final Uint8List request;
  final Uint8List? response;
}

/// The raw sequence of request and response frames of a connection.
final class Capture {
  Capture(this.entries);

  factory Capture.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, Object?>;
    if (map['version'] != _version) {
      throw FormatException('Unsupported Capture version ${map['version']}');
    }
    return Capture([
      for (final entry in (map['entries'] as List).cast<Map>())
        CaptureEntry(
          timestamp: DateTime.parse(entry['timestamp'] as String),
          request: _fromHex(entry['request'] as String),
          response: switch (entry['response']) {
            final String response => _fromHex(response),
            _ => null,
          },
        ),
    ]);
  }

  static const _version = 1;

  final List<CaptureEntry> entries;

  String toJson() => const JsonEncoder.withIndent('  ').convert({
    'version': _version,
    'entries': [
      for (final entry in entries)
        {
          'timestamp': entry.timestamp.toUtc().toIso8601String(),
          'request': _toHex(entry.request),
          'response': entry.response == null ? null : _toHex(entry.response!),
        },
    ],
  });
}

String _toHex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

Uint8List _fromHex(String hex) => Uint8List.fromList([
  for (final b in hex.split(' ')) int.parse(b, radix: 16),
]);

/// A request frame differs from the one the Capture expects next.
final class CaptureMismatch implements Exception {
  const CaptureMismatch(this.index, this.expected, this.actual);

  final int index;

  /// `null` when the Capture has no more entries.
  final Uint8List? expected;
  final Uint8List actual;

  @override
  String toString() =>
      'CaptureMismatch at entry $index: expected '
      '${expected == null ? 'end of Capture' : _toHex(expected!)}, '
      'got ${_toHex(actual)}';
}

/// Replays a [Capture]: every request must match the next captured one.
final class ReplayTransport implements Transport {
  ReplayTransport(this._capture);

  final Capture _capture;
  var _next = 0;
  var _open = false;

  @override
  Future<void> connect() async => _open = true;

  @override
  Future<void> disconnect() async => _open = false;

  @override
  Future<Uint8List> request(
    Uint8List frame, {
    required Duration timeout,
  }) async {
    if (!_open) throw const TransportClosed();
    final index = _next++;
    final entry = index < _capture.entries.length
        ? _capture.entries[index]
        : null;
    if (entry == null || !sameBytes(entry.request, frame)) {
      throw CaptureMismatch(index, entry?.request, frame);
    }
    return entry.response ?? (throw TransportTimeout(timeout));
  }
}

/// Wraps a transport and reports every request with its response (null on
/// a timeout) to [onFrame].
final class TappedTransport implements Transport {
  TappedTransport(this._inner, this._onFrame, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Transport _inner;
  final void Function(CaptureEntry) _onFrame;
  final DateTime Function() _clock;

  @override
  Future<void> connect() => _inner.connect();

  @override
  Future<void> disconnect() => _inner.disconnect();

  @override
  Future<Uint8List> request(
    Uint8List frame, {
    required Duration timeout,
  }) async {
    final timestamp = _clock();
    try {
      final response = await _inner.request(frame, timeout: timeout);
      _report(
        CaptureEntry(timestamp: timestamp, request: frame, response: response),
      );
      return response;
    } on Object {
      // Timeout or any other failure: the request went out, no response.
      _report(
        CaptureEntry(timestamp: timestamp, request: frame, response: null),
      );
      rethrow;
    }
  }

  /// Recording a frame must never change the result of a request.
  void _report(CaptureEntry entry) {
    try {
      _onFrame(entry);
    } on Object {
      // Ignored on purpose.
    }
  }
}

/// The newest frames of a connection, kept even while nobody listens.
const recentFrameLimit = 500;

/// Keeps the newest [recentFrameLimit] frames and passes each one on to a
/// broadcast stream; adding after [close] is ignored.
final class FrameBuffer {
  final _recent = <CaptureEntry>[];
  final _stream = StreamController<CaptureEntry>.broadcast();

  List<CaptureEntry> get recent => List.unmodifiable(_recent);

  Stream<CaptureEntry> get stream => _stream.stream;

  void add(CaptureEntry frame) {
    if (_stream.isClosed) return;
    if (_recent.length >= recentFrameLimit) _recent.removeAt(0);
    _recent.add(frame);
    _stream.add(frame);
  }

  void close() => unawaited(_stream.close());
}

/// Wraps a transport and captures every request and response.
final class CapturingTransport implements Transport {
  CapturingTransport(Transport inner, {DateTime Function()? clock}) {
    _tapped = TappedTransport(inner, _entries.add, clock: clock);
  }

  late final TappedTransport _tapped;
  final _entries = <CaptureEntry>[];

  Capture get capture => Capture(List.unmodifiable(_entries));

  @override
  Future<void> connect() => _tapped.connect();

  @override
  Future<void> disconnect() => _tapped.disconnect();

  @override
  Future<Uint8List> request(Uint8List frame, {required Duration timeout}) =>
      _tapped.request(frame, timeout: timeout);
}

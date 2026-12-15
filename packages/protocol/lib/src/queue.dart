import 'dart:async';

import 'codec.dart';
import 'register.dart';
import 'transport.dart';

/// Order in which waiting requests are sent.
enum QueuePriority { realtime, operation, monitoring }

/// A pending real-time request was replaced by a newer value of the same
/// Command before it was sent.
final class Superseded implements Exception {
  const Superseded();

  @override
  String toString() => 'Superseded by a newer value';
}

/// The LED Controller answered, but with a non-zero ack.
final class RequestRejected implements Exception {
  const RequestRejected(this.ack);

  final int ack;

  @override
  String toString() =>
      'RequestRejected: ack 0x${ack.toRadixString(16).padLeft(2, '0')}';
}

/// The queue of one connection: exactly one request open at a time,
/// real-time before operation before monitoring. Failed requests are never
/// retried.
final class RequestQueue {
  RequestQueue(
    this._transport, {
    Codec? codec,
    this.timeout = const Duration(seconds: 2),
    this.realtimeInterval = const Duration(milliseconds: 100),
  }) : _codec = codec ?? Codec();

  final Transport _transport;
  final Codec _codec;
  final Duration timeout;

  /// Minimum time between two real-time sends (about 10 per second).
  final Duration realtimeInterval;

  final _waiting = {for (final p in QueuePriority.values) p: <_Request>[]};
  var _busy = false;
  var _realtimeHeld = false;
  var _monitoringPauses = 0;

  /// Queues one register access. A real-time request with a [replaceKey]
  /// (the Command id) replaces a waiting one with the same key, which then
  /// fails with [Superseded].
  Future<RegisterResponse> send(
    RegisterTarget target,
    RegisterAccess access, {
    QueuePriority priority = QueuePriority.operation,
    Object? replaceKey,
  }) {
    final request = _Request(target, access, replaceKey);
    final waiting = _waiting[priority]!;
    final replaced = priority == QueuePriority.realtime && replaceKey != null
        ? waiting.indexWhere((r) => r.replaceKey == replaceKey)
        : -1;
    if (replaced >= 0) {
      waiting[replaced].completer.completeError(const Superseded());
      waiting[replaced] = request;
    } else {
      waiting.add(request);
    }
    _pump();
    return request.completer.future;
  }

  /// Holds monitoring requests, e.g. during multi-step flows and flash
  /// operations. Pauses nest; each needs a [resumeMonitoring].
  void pauseMonitoring() => _monitoringPauses++;

  void resumeMonitoring() {
    if (_monitoringPauses > 0) _monitoringPauses--;
    _pump();
  }

  void _pump() {
    if (_busy) return;
    final request = _next();
    if (request == null) return;
    _busy = true;
    _run(request).whenComplete(() {
      _busy = false;
      _pump();
    });
  }

  _Request? _next() {
    final realtime = _waiting[QueuePriority.realtime]!;
    if (!_realtimeHeld && realtime.isNotEmpty) {
      _realtimeHeld = true;
      Timer(realtimeInterval, () {
        _realtimeHeld = false;
        _pump();
      });
      return realtime.removeAt(0);
    }
    final operation = _waiting[QueuePriority.operation]!;
    if (operation.isNotEmpty) return operation.removeAt(0);
    final monitoring = _waiting[QueuePriority.monitoring]!;
    if (_monitoringPauses == 0 && monitoring.isNotEmpty) {
      return monitoring.removeAt(0);
    }
    return null;
  }

  Future<void> _run(_Request request) async {
    try {
      final frame = _codec.encode(request.target, request.access);
      final serial = frame[3];
      final response = decodeResponse(
        await _transport.request(frame, timeout: timeout),
      );
      if (response.serial != serial) {
        throw const FrameException(FrameError.serialMismatch);
      }
      if (!response.ok) throw RequestRejected(response.ack);
      request.completer.complete(response);
    } catch (error, stackTrace) {
      request.completer.completeError(error, stackTrace);
    }
  }
}

final class _Request {
  _Request(this.target, this.access, this.replaceKey);

  final RegisterTarget target;
  final RegisterAccess access;
  final Object? replaceKey;
  final completer = Completer<RegisterResponse>();
}

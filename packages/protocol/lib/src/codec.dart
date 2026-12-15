// The only place that knows bytes, serial number and checksum. Frame layout
// reconstructed from the official VX Pro examples; not yet confirmed on an
// LED Controller (#2).
import 'dart:typed_data';

import 'register.dart';

const _source = 0xFE;
const _headerLength = 18;
const _checksumLength = 2;

/// Assigns serial numbers (0–255, wrapping) and encodes request frames.
final class Codec {
  int _serial = 0;

  Uint8List encode(RegisterTarget target, RegisterAccess access) {
    final frame = encodeRequest(target, access, serial: _serial);
    _serial = (_serial + 1) & 0xFF;
    return frame;
  }
}

/// Encodes one request frame (`55 AA …`).
Uint8List encodeRequest(
  RegisterTarget target,
  RegisterAccess access, {
  required int serial,
}) {
  final data = switch (access) {
    RegisterRead() => const <int>[],
    RegisterWrite(:final data) => data,
  };
  final length = switch (access) {
    RegisterRead(:final length) => length,
    RegisterWrite(:final data) => data.length,
  };
  final frame = Uint8List(_headerLength + data.length + _checksumLength);
  final view = ByteData.sublistView(frame);
  frame
    ..[0] = 0x55
    ..[1] = 0xAA
    ..[2] = 0x00
    ..[3] = serial
    ..[4] = _source
    ..[5] = target.destination
    ..[6] = target.deviceType
    ..[7] = target.output
    ..[10] = access is RegisterWrite ? 0x01 : 0x00
    // shortcut: byte 11 is always 00; NovaMac sends 08 for 0x01000012.
    ..[11] = 0x00
    ..setAll(_headerLength, data);
  view
    ..setUint16(8, target.card, Endian.little)
    ..setUint32(12, access.register, Endian.little)
    ..setUint16(16, length, Endian.little);
  final end = _headerLength + data.length;
  view.setUint16(end, checksum(frame, end), Endian.little);
  return frame;
}

/// Sum of bytes 2 up to [end] (exclusive) plus 0x5555, 16 bit.
int checksum(List<int> frame, int end) {
  var sum = 0x5555;
  for (var i = 2; i < end; i++) {
    sum += frame[i];
  }
  return sum & 0xFFFF;
}

enum FrameError { badHeader, badLength, badChecksum, serialMismatch }

final class FrameException implements Exception {
  const FrameException(this.reason);

  final FrameError reason;

  @override
  String toString() => 'FrameException: ${reason.name}';
}

/// A decoded response frame (`AA 55 …`).
final class RegisterResponse {
  const RegisterResponse({
    required this.ack,
    required this.serial,
    required this.register,
    required this.data,
  });

  /// Frame byte 2; `0x00` means the request was accepted.
  final int ack;
  final int serial;
  final int register;

  /// Bytes read; empty for writes.
  final Uint8List data;

  bool get ok => ack == 0;
}

/// Decodes and checks one complete response frame.
RegisterResponse decodeResponse(Uint8List frame) {
  if (frame.length < _headerLength + _checksumLength ||
      frame[0] != 0xAA ||
      frame[1] != 0x55) {
    throw const FrameException(FrameError.badHeader);
  }
  final view = ByteData.sublistView(frame);
  final length = view.getUint16(16, Endian.little);
  if (frame.length != _headerLength + length + _checksumLength) {
    throw const FrameException(FrameError.badLength);
  }
  final end = _headerLength + length;
  if (view.getUint16(end, Endian.little) != checksum(frame, end)) {
    throw const FrameException(FrameError.badChecksum);
  }
  return RegisterResponse(
    ack: frame[2],
    serial: frame[3],
    register: view.getUint32(12, Endian.little),
    data: Uint8List.sublistView(frame, _headerLength, end),
  );
}

/// Cuts complete response frames from a byte stream (TCP, serial).
final class ResponseReader {
  final _buffer = <int>[];

  /// Adds received bytes and returns every frame completed by them.
  List<Uint8List> add(List<int> bytes) {
    _buffer.addAll(bytes);
    final frames = <Uint8List>[];
    while (true) {
      final start = _findHeader();
      _buffer.removeRange(0, start);
      if (_buffer.length < _headerLength) return frames;
      // shortcut: a corrupt length makes the reader wait for bytes that never
      // come; requests then time out until the connection is lost and
      // rebuilt. A maximum frame size follows once known from Captures (#2).
      final length = _buffer[16] | _buffer[17] << 8;
      final size = _headerLength + length + _checksumLength;
      if (_buffer.length < size) return frames;
      frames.add(Uint8List.fromList(_buffer.sublist(0, size)));
      _buffer.removeRange(0, size);
    }
  }

  int _findHeader() {
    for (var i = 0; i + 1 < _buffer.length; i++) {
      if (_buffer[i] == 0xAA && _buffer[i + 1] == 0x55) return i;
    }
    // Keep a trailing AA, it may start the next header.
    return _buffer.isNotEmpty && _buffer.last == 0xAA
        ? _buffer.length - 1
        : _buffer.length;
  }
}

/// A decoded request frame; what an LED Controller sees. Used by the demo
/// LED Controller.
typedef DecodedRequest = ({
  int serial,
  RegisterTarget target,
  RegisterAccess access,
});

/// Decodes and checks one complete request frame (`55 AA …`).
DecodedRequest decodeRequest(Uint8List frame) {
  if (frame.length < _headerLength + _checksumLength ||
      frame[0] != 0x55 ||
      frame[1] != 0xAA) {
    throw const FrameException(FrameError.badHeader);
  }
  final view = ByteData.sublistView(frame);
  final register = view.getUint32(12, Endian.little);
  final length = view.getUint16(16, Endian.little);
  if (frame[10] > 0x01) throw const FrameException(FrameError.badHeader);
  final write = frame[10] == 0x01;
  final dataLength = write ? length : 0;
  if (frame.length != _headerLength + dataLength + _checksumLength) {
    throw const FrameException(FrameError.badLength);
  }
  final end = _headerLength + dataLength;
  if (view.getUint16(end, Endian.little) != checksum(frame, end)) {
    throw const FrameException(FrameError.badChecksum);
  }
  return (
    serial: frame[3],
    target: RegisterTarget(
      destination: frame[5],
      deviceType: frame[6],
      output: frame[7],
      card: view.getUint16(8, Endian.little),
    ),
    access: write
        ? RegisterWrite(register, frame.sublist(_headerLength, end))
        : RegisterRead(register, length),
  );
}

/// Encodes the response (`AA 55 …`) to [request]: source and destination
/// swapped, [data] for reads, none for writes.
Uint8List encodeResponse(
  DecodedRequest request, {
  List<int> data = const [],
  int ack = 0x00,
}) {
  final (:serial, :target, :access) = request;
  final frame = Uint8List(_headerLength + data.length + _checksumLength);
  final view = ByteData.sublistView(frame);
  frame
    ..[0] = 0xAA
    ..[1] = 0x55
    ..[2] = ack
    ..[3] = serial
    ..[4] = target.destination
    ..[5] = _source
    ..[6] = target.deviceType
    ..[7] = target.output
    ..[10] = access is RegisterWrite ? 0x01 : 0x00
    ..setAll(_headerLength, data);
  view
    ..setUint16(8, target.card, Endian.little)
    ..setUint32(12, access.register, Endian.little)
    ..setUint16(16, data.length, Endian.little);
  final end = _headerLength + data.length;
  view.setUint16(end, checksum(frame, end), Endian.little);
  return frame;
}

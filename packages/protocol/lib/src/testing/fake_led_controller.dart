import 'dart:io';
import 'dart:typed_data';

/// Serves a fake LED Controller on a loopback TCP port: every request frame
/// is answered by [respond]. Close the returned server when done.
Future<ServerSocket> serveLedController(
  Future<Uint8List> Function(Uint8List request) respond,
) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((client) {
    final buffer = <int>[];
    client.listen((bytes) async {
      buffer.addAll(bytes);
      for (final frame in _cutRequests(buffer)) {
        client.add(await respond(frame));
      }
    });
  });
  return server;
}

/// Removes every complete request frame (`55 AA …`) from [buffer].
List<Uint8List> _cutRequests(List<int> buffer) {
  final frames = <Uint8List>[];
  while (buffer.length >= 20) {
    final length = buffer[16] | buffer[17] << 8;
    // Reads carry the expected length but no data.
    final size = 20 + (buffer[10] == 0x01 ? length : 0);
    if (buffer.length < size) break;
    frames.add(Uint8List.fromList(buffer.sublist(0, size)));
    buffer.removeRange(0, size);
  }
  return frames;
}

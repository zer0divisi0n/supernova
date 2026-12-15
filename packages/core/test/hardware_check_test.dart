import 'dart:io';

import 'package:supernova_core/hardware_check.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _host = '127.0.0.1';

/// A fake LED Controller on loopback backed by the demo register memory.
Future<int> _demoLedController() async {
  final demo = DemoTransport(
    registers: {
      0x00000002: [0x01, 0x27],
      0x02000001: [0xFF],
    },
  );
  await demo.connect();
  final server = await serveLedController(
    (request) => demo.request(request, timeout: const Duration(seconds: 1)),
  );
  addTearDown(server.close);
  return server.port;
}

/// A port nothing listens on.
Future<int> _closedPort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}

void main() {
  test('reads the device ID on an open port', () async {
    final port = await _demoLedController();

    final probe = await probePort(_host, port);

    expect(probe.deviceId, [0x01, 0x27]);
    expect(probe.error, isNull);
    expect(probe.capture.entries, hasLength(1));
  });

  test('reports a closed port without a device ID', () async {
    final probe = await probePort(_host, await _closedPort());

    expect(probe.deviceId, isNull);
    expect(probe.error, isA<TransportClosed>());
  });

  test('brightness: Snapshot, write, read back, restore', () async {
    final port = await _demoLedController();

    final check = await checkBrightness(_host, port, percent: 50);

    expect(check.error, isNull);
    expect(check.snapshot, [0xFF]);
    expect(check.afterWrite, [0x7F]);
    expect(check.restored, [0xFF]);
    expect(
      [for (final e in check.capture.entries) e.request[10]],
      [0x00, 0x01, 0x00, 0x01, 0x00],
      reason: 'read, write, read, restore, read',
    );
  });

  test('never writes when the Snapshot cannot be read', () async {
    final server = await serveLedController(
      (request) async => encodeResponse(decodeRequest(request), ack: 0x01),
    );
    addTearDown(server.close);

    final check = await checkBrightness(_host, server.port, percent: 50);

    expect(check.error, isA<RequestRejected>());
    expect(check.snapshot, isNull);
    expect(check.capture.entries.where((e) => e.request[10] == 0x01), isEmpty);
  });

  for (final (name, data) in [
    ('empty', <int>[]),
    ('two bytes', [1, 2]),
  ]) {
    test('never writes when the Snapshot is $name', () async {
      final server = await serveLedController(
        (request) async => encodeResponse(decodeRequest(request), data: data),
      );
      addTearDown(server.close);

      final check = await checkBrightness(_host, server.port, percent: 50);

      expect(check.error, isA<UnexpectedSnapshot>());
      expect(
        check.capture.entries.where((e) => e.request[10] == 0x01),
        isEmpty,
      );
    });
  }

  test('reads the Snapshot from the first Receiving Card', () async {
    final port = await _demoLedController();

    final check = await checkBrightness(_host, port, percent: 50);

    final snapshotRead = check.capture.entries.first.request;
    expect(snapshotRead.sublist(5, 10), [0xFF, 0x01, 0x00, 0x00, 0x00]);
  });
}

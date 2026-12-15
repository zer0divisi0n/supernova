import 'dart:io';

import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _read = RegisterRead(0x00000002, 2);

/// A loopback mock LED Controller; returns its port.
Future<int> _mock() async {
  final memory = DemoTransport(
    registers: {
      0x00000002: [0x01, 0x27],
    },
  );
  await memory.connect();
  final server = await serveLedController(
    (request) => memory.request(request, timeout: const Duration(seconds: 1)),
  );
  addTearDown(server.close);
  return server.port;
}

void main() {
  test('sending before connect fails', () {
    final connection = IsolateConnection(
      () => TcpTransport(host: '127.0.0.1', port: 1),
    );
    addTearDown(connection.close);

    expect(
      connection.send(RegisterTarget.ledController, _read),
      throwsA(isA<TransportClosed>()),
    );
  });

  test('connect spawns the isolate and talks TCP from there', () async {
    final port = await _mock();
    final connection = IsolateConnection(
      () => TcpTransport(host: '127.0.0.1', port: port),
    );
    addTearDown(connection.close);

    await connection.connect();
    final response = await connection.send(RegisterTarget.ledController, _read);

    expect(response.data, [0x01, 0x27]);
  });

  test('a refused connect can be tried again', () async {
    final unused = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = unused.port;
    await unused.close();
    final connection = IsolateConnection(
      () => TcpTransport(host: '127.0.0.1', port: port),
    );
    addTearDown(connection.close);

    await expectLater(connection.connect(), throwsA(isA<TransportClosed>()));
    await expectLater(connection.connect(), throwsA(isA<TransportClosed>()));
  });

  test('after close nothing is sent', () async {
    final port = await _mock();
    final connection = IsolateConnection(
      () => TcpTransport(host: '127.0.0.1', port: port),
    );
    await connection.connect();

    connection.close();

    expect(
      connection.send(RegisterTarget.ledController, _read),
      throwsA(isA<TransportClosed>()),
    );
    expect(connection.connect(), throwsA(isA<TransportClosed>()));
  });
}

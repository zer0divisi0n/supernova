import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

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

  test('a crashed isolate fails calls and is replaced on connect', () async {
    final port = await _mock();
    // Isolates share no statics; a file marks that the crash happened.
    final marker = '${Directory.systemTemp.createTempSync().path}/crashed';
    final connection = IsolateConnection(() => _CrashOnce(port, marker));
    addTearDown(connection.close);
    await connection.connect();

    await expectLater(
      connection.send(RegisterTarget.ledController, _read),
      throwsA(isA<TransportClosed>()),
    );
    await expectLater(
      connection
          .send(RegisterTarget.ledController, _read)
          .timeout(const Duration(seconds: 5)),
      throwsA(isA<TransportClosed>()),
    );

    await connection.connect();
    final response = await connection.send(RegisterTarget.ledController, _read);
    expect(response.data, [0x01, 0x27]);
  });
}

/// Kills its isolate on the first request, once across all isolates.
final class _CrashOnce implements Transport {
  _CrashOnce(int port, this._marker)
    : _inner = TcpTransport(host: '127.0.0.1', port: port);

  final TcpTransport _inner;
  final String _marker;

  @override
  Future<void> connect() => _inner.connect();

  @override
  Future<void> disconnect() => _inner.disconnect();

  @override
  Future<Uint8List> request(Uint8List frame, {required Duration timeout}) {
    final marker = File(_marker);
    if (!marker.existsSync()) {
      marker.createSync();
      Isolate.current.kill(priority: Isolate.immediate);
    }
    return _inner.request(frame, timeout: timeout);
  }
}

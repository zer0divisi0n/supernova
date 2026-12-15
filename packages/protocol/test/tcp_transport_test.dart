import 'dart:io';
import 'dart:typed_data';

import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

const _timeout = Duration(milliseconds: 200);

Uint8List _request(int serial) => encodeRequest(
  RegisterTarget.ledController,
  const RegisterRead(0x00000002, 2),
  serial: serial,
);

/// A loopback server; [onRequest] gets every received chunk.
Future<ServerSocket> _server(
  void Function(Socket client, List<int> bytes) onRequest,
) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((client) => client.listen((bytes) => onRequest(client, bytes)));
  addTearDown(server.close);
  return server;
}

Future<TcpTransport> _connected(ServerSocket server) async {
  final transport = TcpTransport(
    host: InternetAddress.loopbackIPv4.address,
    port: server.port,
  );
  await transport.connect();
  addTearDown(transport.disconnect);
  return transport;
}

void main() {
  test('returns the response, even when it arrives in pieces', () async {
    final server = await _server((client, bytes) async {
      final response = okResponse(Uint8List.fromList(bytes));
      client.add(response.sublist(0, 5));
      await client.flush();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      client.add(response.sublist(5));
    });
    final transport = await _connected(server);

    expect(
      await transport.request(_request(0), timeout: _timeout),
      okResponse(_request(0)),
    );
  });

  test('times out without a response', () async {
    final server = await _server((_, _) {});
    final transport = await _connected(server);

    expect(
      transport.request(_request(0), timeout: _timeout),
      throwsA(isA<TransportTimeout>()),
    );
  });

  test('drops a late response to an earlier request', () async {
    Uint8List? first;
    final server = await _server((client, bytes) {
      final request = Uint8List.fromList(bytes);
      if (first == null) {
        first = request; // Not answered in time.
      } else {
        client
          ..add(okResponse(first!))
          ..add(okResponse(request));
      }
    });
    final transport = await _connected(server);

    await expectLater(
      transport.request(_request(0), timeout: _timeout),
      throwsA(isA<TransportTimeout>()),
    );
    expect(
      await transport.request(_request(1), timeout: _timeout),
      okResponse(_request(1)),
    );
  });

  test('a closed connection fails the open request', () async {
    final server = await _server((client, _) => client.destroy());
    final transport = await _connected(server);

    expect(
      transport.request(_request(0), timeout: _timeout),
      throwsA(isA<TransportClosed>()),
    );
  });

  test('is closed before connect', () {
    expect(
      TcpTransport(
        host: '127.0.0.1',
        port: 1,
      ).request(_request(0), timeout: _timeout),
      throwsA(isA<TransportClosed>()),
    );
  });

  test('a refused connect fails with TransportClosed', () async {
    final unused = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = unused.port;
    await unused.close();

    expect(
      TcpTransport(host: '127.0.0.1', port: port).connect(),
      throwsA(isA<TransportClosed>()),
    );
  });
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

MockLedControllerConfig _config(Map<String, Object?> json) => parseMockConfig(
  jsonEncode({
    'ledControllers': [
      {'name': 'A', 'port': 5200, ...json},
    ],
  }),
).single;

Uint8List _read(RegisterTarget target, int register, int length) =>
    encodeRequest(target, RegisterRead(register, length), serial: 0);

RegisterTarget _card(int output, int card) => RegisterTarget(
  destination: 0x00,
  deviceType: 0x01,
  output: output,
  card: card,
);

/// The data of [response], or null for no answer.
List<int>? _data(Uint8List? response) =>
    response == null ? null : decodeResponse(response).data;

void main() {
  group('configuration', () {
    test('a full LED Controller', () {
      final config = _config({
        'familyId': '622C',
        'hardwareId': 'F639',
        'receivingCards': [4, 2],
        'registers': {'02000001': '7F'},
        'faults': {'delayMs': 50, 'noAnswer': 0.25, 'rejectWrites': true},
      });

      expect(config.name, 'A');
      expect(config.port, 5200);
      expect(config.registers[0x00000002], [0x2C, 0x62]);
      expect(config.registers[0x00000000], [0x39, 0xF6]);
      expect(config.registers[0x02000001], [0x7F]);
      expect(config.receivingCards, [4, 2]);
      expect(config.delay, const Duration(milliseconds: 50));
      expect(config.noAnswer, 0.25);
      expect(config.rejectWrites, isTrue);
    });

    test('defaults: a VX1000 Pro without faults', () {
      final config = _config({});

      expect(config.registers[0x00000002], [0x2B, 0x62]);
      expect(config.receivingCards, isEmpty);
      expect(config.delay, Duration.zero);
      expect(config.noAnswer, 0);
      expect(config.rejectWrites, isFalse);
    });

    test('broken files are reported', () {
      for (final json in [
        '{',
        '{"ledControllers": [{"name": "A"}]}',
        '{"ledControllers": [{"name": "A", "port": 70000}]}',
        '{"ledControllers": [{"name": "A", "port": 1, "familyId": "XYZ"}]}',
        '{"ledControllers": [{"name": "A", "port": 1, "faults": {"noAnswer": 2}}]}',
        '{"ledControllers": [{"name": "A", "port": 1}, {"name": "B", "port": 1}]}',
      ]) {
        expect(
          () => parseMockConfig(json),
          throwsFormatException,
          reason: json,
        );
      }
    });
  });

  test('answers with its configured model', () async {
    final mock = MockLedController(_config({'familyId': '622C'}));

    expect(
      _data(await mock.respond(_read(RegisterTarget.ledController, 2, 2))),
      [0x2C, 0x62],
    );
  });

  test('only existing Receiving Cards answer', () async {
    final mock = MockLedController(
      _config({
        'receivingCards': [4, 2],
      }),
    );

    expect(await mock.respond(_read(_card(0, 3), 0, 2)), isNotNull);
    expect(await mock.respond(_read(_card(0, 4), 0, 2)), isNull);
    expect(await mock.respond(_read(_card(1, 1), 0, 2)), isNotNull);
    expect(await mock.respond(_read(_card(1, 2), 0, 2)), isNull);
    expect(await mock.respond(_read(_card(2, 0), 0, 2)), isNull);
    expect(
      await mock.respond(_read(RegisterTarget.allReceivingCards, 0, 2)),
      isNotNull,
      reason: 'broadcast',
    );
  });

  test('writes are kept, or rejected when configured', () async {
    final keeps = MockLedController(_config({}));
    final write = encodeRequest(
      RegisterTarget.allReceivingCards,
      const RegisterWrite(0x02000001, [0x7F]),
      serial: 0,
    );
    expect(decodeResponse((await keeps.respond(write))!).ack, 0);
    expect(
      _data(
        await keeps.respond(
          _read(RegisterTarget.allReceivingCards, 0x02000001, 1),
        ),
      ),
      [0x7F],
    );

    final rejects = MockLedController(
      _config({
        'faults': {'rejectWrites': true},
      }),
    );
    expect(decodeResponse((await rejects.respond(write))!).ack, isNot(0));
  });

  test('a share of requests gets no answer', () async {
    final silent = MockLedController(
      _config({
        'faults': {'noAnswer': 1},
      }),
    );
    expect(
      await silent.respond(_read(RegisterTarget.ledController, 2, 2)),
      isNull,
    );
  });

  test('answers after the configured delay', () {
    fakeAsync((async) {
      final mock = MockLedController(
        _config({
          'faults': {'delayMs': 200},
        }),
      );
      Uint8List? response;
      mock
          .respond(_read(RegisterTarget.ledController, 2, 2))
          .then((r) => response = r);

      async.elapse(const Duration(milliseconds: 199));
      expect(response, isNull);
      async.elapse(const Duration(milliseconds: 1));
      expect(response, isNotNull);
    });
  });

  test('serves over TCP; a missing answer times out', () async {
    final mock = MockLedController(
      _config({
        'receivingCards': [1],
      }),
    );
    final server = await serveLedController(mock.respond);
    addTearDown(server.close);
    final connection = LocalConnection(
      TcpTransport(host: '127.0.0.1', port: server.port),
    );
    addTearDown(connection.close);
    await connection.connect();

    final present = await connection.send(
      _card(0, 0),
      const RegisterRead(0, 2),
    );
    expect(present.ok, isTrue);
    await expectLater(
      connection.send(_card(0, 1), const RegisterRead(0, 2)),
      throwsA(isA<TransportTimeout>()),
    );
  });
}

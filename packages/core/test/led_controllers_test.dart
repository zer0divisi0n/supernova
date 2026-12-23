import 'dart:async';

import 'package:riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';
import 'package:supernova_core/supernova_core.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:supernova_protocol/testing.dart';
import 'package:test/test.dart';

/// A loopback mock LED Controller answering as a VX1000 Pro; returns its
/// port.
Future<int> _mockVx1000Pro() async {
  final memory = DemoTransport(
    registers: {
      familyIdRegister: [0x2B, 0x62],
    },
  );
  await memory.connect();
  final server = await serveLedController(
    (request) => memory.request(request, timeout: const Duration(seconds: 1)),
  );
  addTearDown(server.close);
  return server.port;
}

/// Waits until [provider] has a value matching [matches].
Future<T> _until<T>(
  ProviderContainer container,
  ProviderListenable<T> provider,
  bool Function(T) matches,
) {
  final done = Completer<T>();
  final subscription = container.listen<T>(provider, (_, next) {
    if (matches(next) && !done.isCompleted) done.complete(next);
  }, fireImmediately: true);
  return done.future
      .timeout(const Duration(seconds: 10))
      .whenComplete(subscription.close);
}

void main() {
  test('an LED Controller added by IP connects and is identified', () async {
    final port = await _mockVx1000Pro();
    final container = ProviderContainer.test();

    final id = container
        .read(ledControllersProvider.notifier)
        .add(name: 'Stage left', endpoint: TcpEndpoint('127.0.0.1', port));

    expect([
      for (final c in container.read(ledControllersProvider)) c.name,
    ], contains('Stage left'));
    final connection = ledControllerConnectionProvider(id);
    unawaited(container.read(connection.notifier).connect());
    await _until(container, connection, (state) => state is Connected);

    final model = await container.read(ledControllerModelProvider(id).future);
    expect(model!.name, 'VX1000 Pro');
    expect(model.outputs, 10);
  });

  test('removing an LED Controller closes its connection', () async {
    final port = await _mockVx1000Pro();
    final container = ProviderContainer.test();
    final ledControllers = container.read(ledControllersProvider.notifier);
    final id = ledControllers.add(
      name: 'Stage left',
      endpoint: TcpEndpoint('127.0.0.1', port),
    );
    final connection = ledControllerConnectionProvider(id);
    await container.read(connection.notifier).connect();

    ledControllers.remove(id);

    expect([
      for (final c in container.read(ledControllersProvider)) c.id,
    ], isNot(contains(id)));
    expect(container.read(connection), const Disconnected());
  });

  test('the same endpoint is not added twice', () {
    final container = ProviderContainer.test();
    final ledControllers = container.read(ledControllersProvider.notifier);
    const endpoint = TcpEndpoint('192.168.0.10', 5200);

    final first = ledControllers.add(name: 'A', endpoint: endpoint);
    final second = ledControllers.add(name: 'B', endpoint: endpoint);

    expect(second, first);
    expect(
      container.read(ledControllersProvider).where((c) => c.id == first),
      hasLength(1),
    );
  });

  group('identifyModel', () {
    test('VX1000 Pro by family', () {
      expect(identifyModel(family: 0x622B, hardware: 0).name, 'VX1000 Pro');
      expect(identifyModel(family: 0x622B, hardware: 0).outputs, 10);
    });

    test('MCTRL300 by hardware', () {
      final model = identifyModel(family: 0x0001, hardware: 0xF639);
      expect(model.name, 'MCTRL300');
      expect(model.outputs, 2);
    });

    test('unknown models keep their IDs', () {
      expect(identifyModel(family: 0x1234, hardware: 0x5678), (
        name: null,
        outputs: null,
        family: 0x1234,
        hardware: 0x5678,
      ));
    });
  });

  test('removing while connecting closes cleanly', () async {
    final port = await _mockVx1000Pro();
    final container = ProviderContainer.test();
    final ledControllers = container.read(ledControllersProvider.notifier);
    final id = ledControllers.add(
      name: 'Stage left',
      endpoint: TcpEndpoint('127.0.0.1', port),
    );

    final connecting = container
        .read(ledControllerConnectionProvider(id).notifier)
        .connect();
    ledControllers.remove(id);
    await connecting;

    expect(container.read(ledControllerModelProvider(id).exists), isFalse);
  });

  test('hosts are matched without case', () {
    final container = ProviderContainer.test();
    final ledControllers = container.read(ledControllersProvider.notifier);

    final first = ledControllers.add(
      name: 'A',
      endpoint: const TcpEndpoint('VX.local', 5200),
    );
    final second = ledControllers.add(
      name: 'B',
      endpoint: const TcpEndpoint('vx.local', 5200),
    );

    expect(second, first);
  });
}

import 'package:fake_async/fake_async.dart';
import 'package:riverpod/riverpod.dart';
import 'package:supernova_core/supernova_core.dart';
import 'package:supernova_protocol/supernova_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('the demo LED Controller is listed', () {
    final container = ProviderContainer.test();

    expect(container.read(ledControllersProvider), [demoLedController]);
  });

  test('the demo LED Controller connects through the real providers', () {
    fakeAsync((async) {
      final container = ProviderContainer.test();
      final connection = container.read(
        ledControllerConnectionProvider(demoLedController.id).notifier,
      );

      connection.connect();
      async.flushMicrotasks();
      expect(
        container.read(ledControllerConnectionProvider(demoLedController.id)),
        const Connected(),
      );

      RegisterResponse? read;
      connection
          .send(
            RegisterTarget.allReceivingCards,
            const RegisterWrite(0x02000001, [0x7F]),
          )
          .then(
            (_) => connection.send(
              RegisterTarget.allReceivingCards,
              const RegisterRead(0x02000001, 1),
            ),
          )
          .then((r) => read = r);
      async.flushMicrotasks();

      expect(read!.data, [0x7F]);
    });
  });

  test('the demo Screen Layout has one Screen of four Cabinets', () {
    final container = ProviderContainer.test();

    final screens = container.read(screenLayoutProvider(demoLedController.id));

    expect(screens, hasLength(1));
    final cabinets = screens.single.cabinets;
    expect(cabinets, hasLength(4));
    expect(
      [
        for (final c in cabinets)
          (c.receivingCard.output, c.receivingCard.card),
      ],
      [(0, 0), (0, 1), (0, 2), (0, 3)],
    );
  });
}

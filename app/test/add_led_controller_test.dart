import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova/sections/led_controllers.dart';
import 'package:supernova_core/supernova_core.dart';

import 'support/harness.dart';

Finder _field(int index) => find.byType(EditableText).at(index);

void main() {
  testWidgets('adds an LED Controller by IP after checking the input', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpHarness(
      tester,
      const SizedBox(width: 800, height: 700, child: LedControllersPage()),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add LED Controller'), findsOneWidget);
    await tester.enterText(_field(0), 'Stage left');
    await tester.enterText(_field(1), 'not a host!');
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter an IP address or host name.'), findsOneWidget);

    await tester.enterText(_field(1), '192.168.1.300');
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter an IP address or host name.'), findsOneWidget);

    await tester.enterText(_field(1), '192.168.0.10');
    await tester.enterText(_field(2), '70000');
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter a port from 1 to 65535.'), findsOneWidget);

    await tester.enterText(_field(2), '5200');
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();

    expect(find.text('Stage left'), findsOneWidget);
    expect(find.textContaining('192.168.0.10:5200'), findsOneWidget);
    expect(
      container.read(ledControllersProvider).last.endpoint,
      const TcpEndpoint('192.168.0.10', 5200),
    );
  });

  testWidgets('rejects an LED Controller that is already listed', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpHarness(
      tester,
      const SizedBox(width: 800, height: 700, child: LedControllersPage()),
    );
    container
        .read(ledControllersProvider.notifier)
        .add(name: 'A', endpoint: const TcpEndpoint('vx.local', 5200));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(_field(1), 'VX.local');
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();

    expect(find.text('This LED Controller is already listed.'), findsOneWidget);
  });

  testWidgets('accepts IPv6 in brackets and shows it bracketed', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpHarness(
      tester,
      const SizedBox(width: 800, height: 700, child: LedControllersPage()),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(_field(1), '[fe80::1]');
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();

    expect(
      container.read(ledControllersProvider).last.endpoint,
      const TcpEndpoint('fe80::1', 5200),
    );
    expect(find.textContaining('[fe80::1]:5200'), findsOneWidget);
  });
}

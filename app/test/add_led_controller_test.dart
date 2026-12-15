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
}

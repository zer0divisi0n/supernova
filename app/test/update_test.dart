import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova/sections/settings_page.dart';
import 'package:supernova_core/supernova_core.dart';

import 'support/harness.dart';

void main() {
  testWidgets('the update check is opt-in and Check now shows the result', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final asked = <Uri>[];
    final container = await pumpHarness(
      tester,
      const SizedBox(width: 800, height: 2200, child: SettingsPage()),
      overrides: [
        appVersionProvider.overrideWithValue('0.1.0'),
        updateFetchProvider.overrideWithValue((uri) async {
          asked.add(uri);
          return jsonEncode({
            'tag_name': 'v0.2.0',
            'html_url':
                'https://github.com/zer0divisi0n/supernova/releases/tag/v0.2.0',
          });
        }),
      ],
    );
    expect(container.read(projectProvider).settings.checkForUpdates, isFalse);
    expect(asked, isEmpty);

    await tester.tap(find.text('On'));
    await tester.pumpAndSettle();
    expect(container.read(projectProvider).settings.checkForUpdates, isTrue);

    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();

    expect(asked, hasLength(1));
    expect(find.textContaining('Supernova 0.2.0 is available'), findsOneWidget);
  });
}

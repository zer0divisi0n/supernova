import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova/licenses.dart';
import 'package:supernova/sections/settings_page.dart';

import 'support/harness.dart';

void main() {
  testWidgets('Settings shows the independence notice', (tester) async {
    await pumpHarness(tester, const SettingsPage());

    expect(find.textContaining('not affiliated with NovaStar'), findsOneWidget);
    expect(find.textContaining('NovaMac'), findsOneWidget);
    expect(find.text('Licenses'), findsOneWidget);
  });

  test("the licenses include NovaMac's MIT license", () async {
    registerLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    final novaMac = entries.where((e) => e.packages.contains('NovaMac'));

    expect(novaMac, hasLength(1));
    expect(
      novaMac.single.paragraphs.map((p) => p.text).join('\n'),
      contains('Copyright (c) 2026 Mikhail Nosachev'),
    );
  });
}

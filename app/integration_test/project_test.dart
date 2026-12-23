import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supernova/app.dart';
import 'package:supernova/widgets/led_controller_list.dart';
import 'package:supernova_core/supernova_core.dart';

/// Starts the real app on [file], like main() does with the support folder.
Future<ProviderContainer> _start(WidgetTester tester, File file) async {
  final store = await FileProjectStore.open(file);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [projectStoreProvider.overrideWithValue(store)],
      child: const SupernovaApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(SupernovaApp)));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the support folder is available', (tester) async {
    final folder = await getApplicationSupportDirectory();
    // ignore: avoid_print
    print('Project folder: ${folder.path}');
    expect(folder.path, contains('Supernova'));
  });

  testWidgets('LED Controllers and language survive a restart', (tester) async {
    final dir = Directory.systemTemp.createTempSync('supernova');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}project.json');

    final first = await _start(tester, file);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'Stage left');
    await tester.enterText(fields.at(1), '127.0.0.1');
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('German'));
    await tester.pumpAndSettle();
    await first.read(projectProvider.notifier).saved;

    // Restart: a fresh app on the same file.
    await tester.pumpWidget(const SizedBox());
    await _start(tester, file);

    expect(find.text('Einstellungen'), findsWidgets);
    await tester.tap(find.text('LED-Controller').first);
    await tester.pumpAndSettle();
    // The status bar shows the name too; check the list.
    expect(
      find.descendant(
        of: find.byType(LedControllerList),
        matching: find.text('Stage left'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('127.0.0.1:5200'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

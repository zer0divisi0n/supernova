import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova/crash_reporter.dart';
import 'package:supernova/sections/settings_page.dart';
import 'package:supernova_core/supernova_core.dart';

import 'support/harness.dart';

void main() {
  testWidgets('diagnostics are shown only at Expert', (tester) async {
    tester.view
      ..physicalSize = const Size(1000, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpHarness(
      tester,
      const SizedBox(width: 800, height: 2200, child: SettingsPage()),
    );
    container.read(logProvider.notifier).warning('demo', 'Request timed out');
    await tester.pumpAndSettle();
    expect(find.text('Diagnostics'), findsNothing);

    container.read(currentLevelProvider.notifier).change(Level.expert);
    await tester.pumpAndSettle();

    expect(find.text('Diagnostics'), findsOneWidget);
    expect(find.text('Export log'), findsOneWidget);
    expect(find.textContaining('Request timed out'), findsOneWidget);
    expect(
      find.text('Crash reports stay on this device; nothing is sent.'),
      findsOneWidget,
    );
  });

  test('the crash reporter keeps a crash file and logs it', () async {
    final dir = Directory.systemTemp.createTempSync('crashes');
    addTearDown(() => dir.deleteSync(recursive: true));
    final container = ProviderContainer.test();
    final reporter = CrashReporter(dir, container.read(logProvider.notifier));

    reporter.report(StateError('boom'), StackTrace.current);
    await Future<void>.delayed(Duration.zero);

    final file = dir.listSync().single as File;
    expect(file.readAsStringSync(), contains('boom'));
    expect(
      container.read(logProvider).single,
      isA<LogEntry>().having((e) => e.level, 'level', LogLevel.error),
    );
  });

  test('repeated crashes are written once, and old reports are dropped', () {
    final dir = Directory.systemTemp.createTempSync('crashes');
    addTearDown(() => dir.deleteSync(recursive: true));
    final container = ProviderContainer.test();
    final reporter = CrashReporter(
      dir,
      container.read(logProvider.notifier),
      maxFiles: 3,
    );

    for (var i = 0; i < 5; i++) {
      reporter.report(StateError('same'), null);
    }
    expect(dir.listSync(), hasLength(1));

    for (var i = 0; i < 5; i++) {
      reporter.report(StateError('error $i'), null);
    }
    expect(dir.listSync(), hasLength(3));
    expect(reporter.count, 3);
  });
}

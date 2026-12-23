import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:supernova/app.dart';
import 'package:supernova/settings.dart';
import 'package:supernova/shell/status_bar.dart';
import 'package:supernova/widgets/connection_badge.dart';
import 'package:supernova_core/supernova_core.dart';

const _desktop = Size(1280, 800);
const _phone = Size(390, 844);
const _phoneLandscape = Size(844, 390);
const _iPadMini = Size(744, 1133);

const _sections = [
  'LED Controllers',
  'Screens',
  'Groups',
  'Cabinet Library',
  'Journal',
  'Settings',
];

/// Pumps the app at [size]; returns its provider container.
Future<ProviderContainer> _pumpApp(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: SupernovaApp()));
  await tester.pumpAndSettle();
  // Disposing the providers stops heartbeat timers before the test ends.
  addTearDown(() => tester.pumpWidget(const SizedBox()));
  return ProviderScope.containerOf(tester.element(find.byType(SupernovaApp)));
}

void main() {
  testWidgets('desktop shows a sidebar with every section', (tester) async {
    await _pumpApp(tester, _desktop);

    expect(find.byType(FSidebar), findsOneWidget);
    expect(find.byType(FBottomNavigationBar), findsNothing);
    for (final section in _sections) {
      expect(
        find.descendant(
          of: find.byType(FSidebar),
          matching: find.text(section),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('phone shows section icons and a Settings gear', (tester) async {
    await _pumpApp(tester, _phone);

    final bar = find.byType(FBottomNavigationBar);
    expect(bar, findsOneWidget);
    expect(find.byType(FSidebar), findsNothing);
    expect(find.descendant(of: bar, matching: find.byType(Text)), findsNothing);
    for (final section in _sections.take(5)) {
      expect(
        find.descendant(
          of: bar,
          matching: find.bySemanticsLabel(RegExp('^$section')),
        ),
        findsOneWidget,
        reason: section,
      );
    }
    expect(find.text('LED Controllers'), findsWidgets, reason: 'header title');

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget, reason: 'header title');
  });

  testWidgets('an iPad mini in portrait shows the sidebar', (tester) async {
    await _pumpApp(tester, _iPadMini);

    expect(find.byType(FSidebar), findsOneWidget);
  });

  testWidgets('a phone in landscape keeps the bottom bar', (tester) async {
    await _pumpApp(tester, _phoneLandscape);

    expect(find.byType(FBottomNavigationBar), findsOneWidget);
    expect(find.byType(FSidebar), findsNothing);
  });

  testWidgets('German fits on a phone', (tester) async {
    final container = await _pumpApp(tester, _phone);

    container.read(appLanguageProvider.notifier).change(const Locale('de'));
    await tester.pumpAndSettle();

    // The phone header shows the section name.
    expect(find.text('LED-Controller'), findsWidgets);
  });

  testWidgets('navigates to a section', (tester) async {
    await _pumpApp(tester, _desktop);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('the Level switch in Settings changes the Level', (tester) async {
    final container = await _pumpApp(tester, _desktop);
    expect(container.read(currentLevelProvider), Level.basic);
    expect(find.text('Expert'), findsNothing, reason: 'not in the header');

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Expert'));
    await tester.pumpAndSettle();

    expect(container.read(currentLevelProvider), Level.expert);
  });

  testWidgets('Arm asks for confirmation, then Live Mode is armed', (
    tester,
  ) async {
    final container = await _pumpApp(tester, _desktop);

    await tester.tap(find.text('Arm Live Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Arm Live Mode?'), findsOneWidget);
    expect(container.read(liveModeProvider), isFalse);

    await tester.tap(find.text('Arm'));
    await tester.pumpAndSettle();

    expect(container.read(liveModeProvider), isTrue);
    expect(find.text('End Live Mode'), findsOneWidget);
  });

  testWidgets('cancelling the confirmation leaves Live Mode off', (
    tester,
  ) async {
    final container = await _pumpApp(tester, _desktop);

    await tester.tap(find.text('Arm Live Mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(container.read(liveModeProvider), isFalse);
  });

  testWidgets('the status bar follows the demo connection', (tester) async {
    await _pumpApp(tester, _desktop);
    expect(find.text('Disconnected'), findsWidgets);

    await tester.tap(find.text('Connect').first);
    await tester.pumpAndSettle();

    expect(find.text('Connected'), findsWidgets);
  });

  testWidgets('shows German texts when German is selected', (tester) async {
    final container = await _pumpApp(tester, _desktop);

    container.read(appLanguageProvider.notifier).change(const Locale('de'));
    await tester.pumpAndSettle();

    expect(find.text('Einstellungen'), findsOneWidget);
    expect(find.text('Live-Modus scharf schalten'), findsOneWidget);
  });

  testWidgets('the status bar shows a dot per LED Controller, no buttons', (
    tester,
  ) async {
    await _pumpApp(tester, _desktop);
    final statusBar = find.byType(StatusBar);
    expect(
      find.descendant(of: statusBar, matching: find.byType(FButton)),
      findsNothing,
    );

    await tester.tap(find.text('Connect').first);
    await tester.pumpAndSettle();

    final dot = tester.widget<ConnectionDot>(
      find.descendant(of: statusBar, matching: find.byType(ConnectionDot)),
    );
    expect(dot.state, const Connected());
    expect(connectionColor(const Connected()), connectedGreen);
    expect(find.bySemanticsLabel('Demo: Connected'), findsOneWidget);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supernova/l10n/generated/app_localizations.dart';
import 'package:supernova/theme/theme.dart';

/// Pumps [child] with theme, English texts and a provider scope; returns the
/// provider container.
Future<ProviderContainer> pumpHarness(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
}) async {
  final theme = appTheme(dark: true);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          FLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => FTheme(data: theme, child: child!),
        home: Center(child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Disposing the providers stops heartbeat timers before the test ends.
  addTearDown(() => tester.pumpWidget(const SizedBox()));
  return ProviderScope.containerOf(tester.element(find.byWidget(child)));
}

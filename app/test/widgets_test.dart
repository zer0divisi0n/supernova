import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supernova/widgets/confirmation.dart';
import 'package:supernova/widgets/led_controller_list.dart';
import 'package:supernova/widgets/level_gate.dart';
import 'package:supernova/widgets/realtime_slider.dart';
import 'package:supernova_core/supernova_core.dart';

import 'support/harness.dart';

/// A button that opens a confirmation and keeps its result.
class _Opener extends StatefulWidget {
  const _Opener({this.typedWord, this.plan = const []});

  final String? typedWord;
  final List<String> plan;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  bool? result;

  @override
  Widget build(BuildContext context) => FButton(
    mainAxisSize: .min,
    onPress: () async {
      final confirmed = await confirmWrite(
        context,
        title: 'Save to flash?',
        body: 'Writes the Receiving Cards permanently.',
        confirmLabel: 'Save',
        typedWord: widget.typedWord,
        plan: widget.plan,
      );
      setState(() => result = confirmed);
    },
    child: Text('open ${result ?? '-'}'),
  );
}

void main() {
  group('confirmation dialog', () {
    testWidgets('returns true when confirmed', (tester) async {
      await pumpHarness(tester, const _Opener());

      await tester.tap(find.text('open -'));
      await tester.pumpAndSettle();
      expect(find.text('Save to flash?'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('open true'), findsOneWidget);
    });

    testWidgets('returns false when cancelled', (tester) async {
      await pumpHarness(tester, const _Opener());

      await tester.tap(find.text('open -'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('open false'), findsOneWidget);
    });

    testWidgets('flash: Confirm only works after typing the exact word', (
      tester,
    ) async {
      await pumpHarness(
        tester,
        const _Opener(typedWord: 'FLASH', plan: ['Write 0x02100000']),
      );
      await tester.tap(find.text('open -'));
      await tester.pumpAndSettle();
      expect(find.text('Write 0x02100000'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Save to flash?'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'flash');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Save to flash?'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'FLASH');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('open true'), findsOneWidget);
    });
  });

  testWidgets('Level gate shows its child from its Level on', (tester) async {
    final container = await pumpHarness(
      tester,
      const LevelGate(minimum: Level.advanced, child: Text('gamma')),
    );
    expect(find.text('gamma'), findsNothing);

    container.read(currentLevelProvider.notifier).change(Level.advanced);
    await tester.pump();
    expect(find.text('gamma'), findsOneWidget);

    container.read(currentLevelProvider.notifier).change(Level.expert);
    await tester.pump();
    expect(find.text('gamma'), findsOneWidget);
  });

  testWidgets('real-time slider reports whole values within the range', (
    tester,
  ) async {
    final percent =
        deviceCommand('setBrightness').parameters.single as IntegerParameter;
    final reported = <int>[];
    var value = 50;
    await pumpHarness(
      tester,
      SizedBox(
        width: 400,
        child: StatefulBuilder(
          builder: (context, setState) => RealtimeSlider(
            label: 'Brightness',
            parameter: percent,
            value: value,
            onChanged: (v) => setState(() {
              reported.add(v);
              value = v;
            }),
          ),
        ),
      ),
    );
    expect(find.text('Brightness'), findsOneWidget);
    expect(find.text('50 %'), findsOneWidget);

    await tester.drag(find.byType(FSlider), const Offset(1000, 0));
    await tester.pumpAndSettle();
    expect(reported, isNotEmpty);
    expect(reported.last, 100);
    expect(find.text('100 %'), findsOneWidget);

    // A tap moves the thumb there.
    await tester.tapAt(
      tester.getCenter(find.byType(FSlider)).translate(-199, 0),
    );
    await tester.pumpAndSettle();
    expect(reported.last, 0);
    expect(reported.every((v) => v >= 0 && v <= 100), isTrue);
  });

  testWidgets('LED Controller list shows status and connects', (tester) async {
    await pumpHarness(
      tester,
      const SizedBox(width: 600, child: LedControllerList()),
    );
    expect(find.text('Demo'), findsOneWidget);
    expect(
      find.text('Model known after connecting · in-memory demo'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(FBadge),
        matching: find.text('Disconnected'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(FBadge),
        matching: find.text('Connected'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('VX1000 Pro, 10 Outputs · in-memory demo'),
      findsOneWidget,
    );
  });

  testWidgets('real-time slider copes with a value outside its range', (
    tester,
  ) async {
    final percent =
        deviceCommand('setBrightness').parameters.single as IntegerParameter;
    await pumpHarness(
      tester,
      SizedBox(
        width: 400,
        child: RealtimeSlider(
          label: 'Brightness',
          parameter: percent,
          value: 150,
          onChanged: (_) {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('100 %'), findsOneWidget);
  });
}

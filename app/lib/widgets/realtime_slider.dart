import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

/// A slider for a real-time value of the command catalog, e.g. brightness.
/// Reports whole values within the parameter's range while dragging; the
/// queue limits how often they are sent (#29).
class RealtimeSlider extends StatelessWidget {
  const RealtimeSlider({
    required this.label,
    required this.parameter,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final IntegerParameter parameter;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final IntegerParameter(:min, :max, :unit) = parameter;
    final range = max - min;
    // A stale or unconfirmed reading may lie outside the range.
    final fraction = (value.clamp(min, max) - min) / range;
    final typography = context.theme.typography;
    // Tooltip and screen readers show the value, not the track percentage.
    String format(double fraction) {
      final v = (min + fraction * range).round();
      return unit == null ? '$v' : '$v $unit';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: typography.body.sm)),
            Text(format(fraction), style: typography.body.sm),
          ],
        ),
        FSlider(
          tooltipBuilder: (_, fraction) => Text(format(fraction)),
          semanticValueFormatterCallback: format,
          control: .liftedContinuous(
            value: FSliderValue(max: fraction),
            onChange: (slider) {
              final next = (min + slider.max * range).round();
              if (next != value) onChanged(next);
            },
          ),
        ),
      ],
    );
  }
}

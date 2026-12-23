import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// A row of buttons of which one is selected, like a segmented control.
class ChoiceButtons<T> extends StatelessWidget {
  const ChoiceButtons({
    required this.choices,
    required this.selected,
    required this.onChange,
    super.key,
  });

  /// Value and label of each button, in order.
  final List<(T, String)> choices;
  final T selected;
  final ValueChanged<T> onChange;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    children: [
      for (final (value, label) in choices)
        FButton(
          size: .sm,
          mainAxisSize: .min,
          variant: value == selected ? .primary : .outline,
          selected: value == selected,
          onPress: () => onChange(value),
          child: Text(label),
        ),
    ],
  );
}

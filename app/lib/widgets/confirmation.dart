import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../l10n/generated/app_localizations.dart';

/// Asks the user to confirm a write (#11); true only if confirmed.
///
/// [plan] lists what will happen. With a [typedWord] (flash, Expert only)
/// Confirm stays disabled until exactly that word is typed.
Future<bool> confirmWrite(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  List<String> plan = const [],
  String? typedWord,
}) async {
  final confirmed = await showFDialog<bool>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      builder: (context, style) => _Confirmation(
        style: style,
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        plan: plan,
        typedWord: typedWord,
      ),
    ),
  );
  return confirmed ?? false;
}

class _Confirmation extends StatefulWidget {
  const _Confirmation({
    required this.style,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.plan,
    required this.typedWord,
  });

  final FDialogStyle style;
  final String title;
  final String body;
  final String confirmLabel;
  final List<String> plan;
  final String? typedWord;

  @override
  State<_Confirmation> createState() => _ConfirmationState();
}

class _ConfirmationState extends State<_Confirmation> {
  var _typed = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final word = widget.typedWord;
    final unlocked = word == null || _typed == word;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: widget.style.titleTextStyle),
        const SizedBox(height: 8),
        Text(widget.body, style: widget.style.bodyTextStyle),
        if (widget.plan.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final step in widget.plan)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: widget.style.bodyTextStyle),
                Expanded(child: Text(step, style: widget.style.bodyTextStyle)),
              ],
            ),
        ],
        if (word != null) ...[
          const SizedBox(height: 16),
          FTextField(
            label: Text(l10n.typeToConfirm(word)),
            autofocus: true,
            control: .managed(
              onChange: (value) => setState(() => _typed = value.text),
            ),
          ),
        ],
        const SizedBox(height: 16),
        FButton(
          variant: .destructive,
          onPress: unlocked ? () => Navigator.of(context).pop(true) : null,
          child: Text(widget.confirmLabel),
        ),
        const SizedBox(height: 8),
        FButton(
          variant: .outline,
          onPress: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

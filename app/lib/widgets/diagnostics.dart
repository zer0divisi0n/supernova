import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supernova_core/supernova_core.dart';

import '../crash_reporter.dart';
import '../l10n/generated/app_localizations.dart';

/// Log and frame Captures for the debug view (Expert, #53).
class DiagnosticsPanel extends ConsumerWidget {
  const DiagnosticsPanel({super.key});

  /// Entries and frames shown; the exports contain everything kept.
  static const _shown = 50;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final small = theme.typography.body.xs;
    final log = ref.watch(logProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.diagnostics, style: theme.typography.body.md),
        const SizedBox(height: 8),
        Text(l10n.crashLocalOnly, style: theme.typography.body.sm),
        if (ref.watch(crashReporterProvider) case final reporter?)
          Text(
            l10n.crashCount(reporter.count),
            style: theme.typography.body.sm,
          ),
        const SizedBox(height: 16),
        _Heading(
          title: l10n.log,
          action: l10n.exportLog,
          onExport: () => _export(
            ref,
            'supernova-log.jsonl',
            exportLog(ref.read(logProvider)),
          ),
        ),
        for (final entry in log.reversed.take(_shown))
          Text(_line(entry), style: small),
        if (log.isEmpty) Text(l10n.noLogEntries, style: small),
        for (final ledController in ref.watch(ledControllersProvider)) ...[
          const SizedBox(height: 16),
          _Frames(ledController),
        ],
      ],
    );
  }

  static String _line(LogEntry entry) {
    final time = entry.time.toIso8601String().substring(11, 19);
    final error = entry.error == null ? '' : ' (${entry.error})';
    return '$time ${entry.level.name} ${entry.source}: ${entry.message}$error';
  }
}

class _Frames extends ConsumerWidget {
  const _Frames(this.ledController);

  final LedController ledController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final small = context.theme.typography.body.xs;
    final frames = ref.watch(framesProvider(ledController.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(
          title: '${l10n.capture}: ${ledController.name}',
          action: l10n.exportCapture,
          onExport: () => _export(
            ref,
            // Ids may contain ':' (IPv6), which Windows forbids in names.
            'supernova-${ledController.id.replaceAll(RegExp('[^A-Za-z0-9.-]'), '_')}'
            '-capture.json',
            Capture(ref.read(framesProvider(ledController.id))).toJson(),
          ),
        ),
        for (final frame in frames.reversed.take(DiagnosticsPanel._shown)) ...[
          Text('> ${_hex(frame.request)}', style: small),
          Text(
            frame.response == null
                ? '< ${l10n.noResponse}'
                : '< ${_hex(frame.response!)}',
            style: small,
          ),
        ],
        if (frames.isEmpty) Text(l10n.noFrames, style: small),
      ],
    );
  }

  static String _hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.title,
    required this.action,
    required this.onExport,
  });

  final String title;
  final String action;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: context.theme.typography.body.sm)),
      FButton(
        size: .xs,
        mainAxisSize: .min,
        variant: .outline,
        prefix: const Icon(FLucideIcons.download),
        onPress: onExport,
        child: Text(action),
      ),
    ],
  );
}

/// Asks where to save and writes [content] there.
///
/// shortcut: the save dialog exists on desktop only; iPad and Android get a
/// share sheet later.
Future<void> _export(WidgetRef ref, String name, String content) async {
  try {
    final location = await getSaveLocation(suggestedName: name);
    if (location == null) return;
    await File(location.path).writeAsString(content);
  } on Object catch (e) {
    ref.read(logProvider.notifier).warning('export', 'Export failed', error: e);
  }
}

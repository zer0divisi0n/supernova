import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supernova_core/supernova_core.dart';

/// Keeps uncaught errors as files in [folder] and in the log. Local only:
/// nothing is sent anywhere without explicit consent (#53). The same error
/// within 10 s is written once; only the newest [maxFiles] are kept.
class CrashReporter {
  CrashReporter(this.folder, this._log, {this.maxFiles = 20});

  final Directory folder;
  final Log _log;
  final int maxFiles;
  String? _last;
  DateTime? _lastTime;
  var _written = 0;

  /// Routes Flutter and platform errors here, after any earlier handler.
  void install() {
    final previousFlutter = FlutterError.onError;
    FlutterError.onError = (details) {
      previousFlutter?.call(details);
      report(details.exception, details.stack);
    };
    final previousPlatform = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      if (kDebugMode) debugPrint('Uncaught: $error\n$stack');
      report(error, stack);
      return previousPlatform?.call(error, stack) ?? true;
    };
  }

  /// Crash reports on this device.
  int get count {
    try {
      return _reports().length;
    } on Object {
      return 0;
    }
  }

  void report(Object error, StackTrace? stack) {
    final text = '$error';
    final now = DateTime.now().toUtc();
    if (text == _last &&
        _lastTime != null &&
        now.difference(_lastTime!) < const Duration(seconds: 10)) {
      return;
    }
    _last = text;
    _lastTime = now;
    try {
      _log.error('crash', 'Uncaught error', error: error);
      folder.createSync(recursive: true);
      final stamp = now.toIso8601String().replaceAll(RegExp('[:.]'), '-');
      File(
        '${folder.path}${Platform.pathSeparator}crash-$stamp-${_written++}.txt',
      ).writeAsStringSync('${now.toIso8601String()}\n$error\n\n$stack\n');
      final reports = _reports()..sort((a, b) => a.path.compareTo(b.path));
      for (final old in reports.take(reports.length - maxFiles)) {
        old.deleteSync();
      }
    } on Object {
      // A crash report must not crash.
    }
  }

  List<File> _reports() => folder
      .listSync()
      .whereType<File>()
      .where((f) => f.uri.pathSegments.last.startsWith('crash-'))
      .toList();
}

/// The installed reporter; main() overrides it.
final crashReporterProvider = Provider<CrashReporter?>((ref) => null);

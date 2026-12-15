import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supernova_core/supernova_core.dart';

/// Keeps uncaught errors as files in [folder] and in the log. Local only:
/// nothing is sent anywhere without explicit consent (#53).
class CrashReporter {
  CrashReporter(this.folder, this._log);

  final Directory folder;
  final Log _log;

  /// Routes Flutter and platform errors here.
  void install() {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      report(details.exception, details.stack);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack);
      return true;
    };
  }

  void report(Object error, StackTrace? stack) {
    _log.error('crash', 'Uncaught error', error: error);
    try {
      folder.createSync(recursive: true);
      final time = DateTime.now().toUtc();
      final stamp = time.toIso8601String().replaceAll(RegExp('[:.]'), '-');
      File('${folder.path}${Platform.pathSeparator}crash-$stamp.txt')
          .writeAsStringSync('${time.toIso8601String()}\n$error\n\n$stack\n');
    } on Object {
      // The log already has it; a crash report must not crash.
    }
  }
}

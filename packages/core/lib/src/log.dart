// Structured log (#53): kept in memory for the debug view and written to a
// file by the app. Local only; nothing is sent anywhere.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'log.g.dart';

enum LogLevel { debug, info, warning, error }

typedef LogEntry = ({
  DateTime time,
  LogLevel level,
  String source,
  String message,
  String? error,
});

/// Entries kept in memory; the file keeps more.
const logLimit = 2000;

Map<String, Object?> _json(LogEntry entry) => {
  'time': entry.time.toUtc().toIso8601String(),
  'level': entry.level.name,
  'source': entry.source,
  'message': entry.message,
  if (entry.error != null) 'error': entry.error,
};

/// One JSON object per line.
String exportLog(List<LogEntry> entries) =>
    entries.map((entry) => '${jsonEncode(_json(entry))}\n').join();

/// Where log entries go besides memory.
abstract interface class LogSink {
  void write(LogEntry entry);
}

/// Appends JSON Lines to a file. A file over [maxBytes] at start moves to
/// `.old`, replacing the previous one.
final class FileLogSink implements LogSink {
  FileLogSink(File file, {int maxBytes = 5 * 1024 * 1024}) {
    if (file.existsSync() && file.lengthSync() > maxBytes) {
      file.renameSync('${file.path}.old');
    }
    _sink = file.openWrite(mode: FileMode.append);
  }

  late final IOSink _sink;

  @override
  void write(LogEntry entry) => _sink.writeln(jsonEncode(_json(entry)));

  Future<void> flush() => _sink.flush();

  Future<void> close() => _sink.close();
}

/// The app overrides this with its [FileLogSink].
@Riverpod(keepAlive: true)
LogSink? logSink(Ref ref) => null;

/// The newest [logLimit] entries.
@Riverpod(keepAlive: true)
class Log extends _$Log {
  @override
  List<LogEntry> build() => const [];

  void debug(String source, String message) =>
      _add(LogLevel.debug, source, message, null);

  void info(String source, String message) =>
      _add(LogLevel.info, source, message, null);

  void warning(String source, String message, {Object? error}) =>
      _add(LogLevel.warning, source, message, error);

  void error(String source, String message, {Object? error}) =>
      _add(LogLevel.error, source, message, error);

  void _add(LogLevel level, String source, String message, Object? error) {
    final entry = (
      time: DateTime.now(),
      level: level,
      source: source,
      message: message,
      error: error?.toString(),
    );
    ref.read(logSinkProvider)?.write(entry);
    // Deferred, so any provider may log, even while it is being built.
    scheduleMicrotask(() {
      if (!ref.mounted) return;
      final kept = state.length >= logLimit
          ? state.sublist(state.length - logLimit + 1)
          : state;
      state = [...kept, entry];
    });
  }
}

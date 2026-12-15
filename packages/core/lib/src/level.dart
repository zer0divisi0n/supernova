import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'level.g.dart';

/// How much the interface shows.
enum Level {
  basic,
  advanced,
  expert;

  /// Each Level includes the ones below it.
  bool includes(Level other) => index >= other.index;
}

/// The Level the app currently shows. PIN prompts follow in #32. Kept alive:
/// the Level must not reset when no view watches it.
@Riverpod(keepAlive: true)
class CurrentLevel extends _$CurrentLevel {
  @override
  Level build() => Level.basic;

  void change(Level level) => state = level;
}

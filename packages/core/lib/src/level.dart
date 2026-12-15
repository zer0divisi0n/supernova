import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'level.g.dart';

/// How much the interface shows.
enum Level { basic, advanced, expert }

/// The Level the app currently shows. PIN prompts follow in #32.
@riverpod
class CurrentLevel extends _$CurrentLevel {
  @override
  Level build() => Level.basic;

  void change(Level level) => state = level;
}

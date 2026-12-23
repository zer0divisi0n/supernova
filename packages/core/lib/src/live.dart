import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'live.g.dart';

/// Whether Live Mode is armed. Always starts off (#32).
///
/// shortcut: live PIN and per-Target Arm follow with #36.
@Riverpod(keepAlive: true)
class LiveMode extends _$LiveMode {
  @override
  bool build() => false;

  /// Call only after the user confirmed.
  void arm() => state = true;

  void end() => state = false;
}

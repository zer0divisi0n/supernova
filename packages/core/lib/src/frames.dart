// Frame Capture for the debug view (#53): the newest frames of each LED
// Controller, exportable as a Capture for replay (#30).

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

import 'connection.dart';
import 'screen_layout.dart';

part 'frames.g.dart';

/// Frames kept per LED Controller.
const frameLimit = 500;

@Riverpod(keepAlive: true)
class Frames extends _$Frames {
  @override
  List<CaptureEntry> build(String ledControllerId) {
    // A removed LED Controller has no connection to read from.
    final known = ref
        .read(ledControllersProvider)
        .any((c) => c.id == ledControllerId);
    if (!known) return const [];
    final connection = ref.watch(registerConnectionProvider(ledControllerId));
    final subscription = connection.frames.listen((frame) {
      final kept = state.length >= frameLimit
          ? state.sublist(state.length - frameLimit + 1)
          : state;
      state = [...kept, frame];
    });
    ref.onDispose(subscription.cancel);
    return connection.recentFrames;
  }

  void clear() => state = const [];
}

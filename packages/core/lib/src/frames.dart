// Frame Capture for the debug view (#53): the newest frames of each LED
// Controller, exportable as a Capture for replay (#30).

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

import 'connection.dart';

part 'frames.g.dart';

/// Frames kept per LED Controller.
const frameLimit = 500;

@Riverpod(keepAlive: true)
class Frames extends _$Frames {
  @override
  List<CaptureEntry> build(String ledControllerId) {
    final subscription = ref
        .watch(registerConnectionProvider(ledControllerId))
        .frames
        .listen((frame) {
          final kept = state.length >= frameLimit
              ? state.sublist(state.length - frameLimit + 1)
              : state;
          state = [...kept, frame];
        });
    ref.onDispose(subscription.cancel);
    return const [];
  }

  void clear() => state = const [];
}

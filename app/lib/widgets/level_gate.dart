import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supernova_core/supernova_core.dart';

/// Shows [child] only from Level [minimum] on; each Level includes the one
/// below (#32).
class LevelGate extends ConsumerWidget {
  const LevelGate({required this.minimum, required this.child, super.key});

  final Level minimum;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(currentLevelProvider).index >= minimum.index
      ? child
      : const SizedBox.shrink();
}

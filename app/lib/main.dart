import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supernova_core/supernova_core.dart';

void main() {
  runApp(const ProviderScope(child: SupernovaApp()));
}

class SupernovaApp extends ConsumerWidget {
  const SupernovaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(currentLevelProvider);
    return MaterialApp(
      title: 'Supernova',
      home: Scaffold(body: Center(child: Text('Supernova · ${level.name}'))),
    );
  }
}

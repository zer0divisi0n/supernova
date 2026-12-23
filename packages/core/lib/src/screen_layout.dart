import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'connection.dart';
import 'controller_model.dart';
import 'frames.dart';
import 'demo.dart';
import 'model.dart';
import 'project_store.dart';

part 'screen_layout.g.dart';

/// The id of the LED Controller at [endpoint]; host names ignore case.
String ledControllerIdOf(TcpEndpoint endpoint) =>
    'tcp-${endpoint.host.toLowerCase()}-${endpoint.port}';

/// The LED Controllers: the built-in demo and those saved in the Project.
@Riverpod(keepAlive: true)
class LedControllers extends _$LedControllers {
  @override
  List<LedController> build() => [
    demoLedController,
    ...ref.watch(projectProvider.select((p) => p.ledControllers)),
  ];

  List<LedController> get _saved => ref.read(projectProvider).ledControllers;

  /// Adds an LED Controller and returns its id; an endpoint already in the
  /// list is not added again.
  String add({required String name, required TcpEndpoint endpoint}) {
    final id = ledControllerIdOf(endpoint);
    if (!state.any((c) => c.id == id)) {
      ref.read(projectProvider.notifier).changeLedControllers([
        ..._saved,
        (id: id, name: name, endpoint: endpoint),
      ]);
    }
    return id;
  }

  /// Removes an LED Controller and closes its connection.
  void remove(String id) {
    ref.read(projectProvider.notifier).changeLedControllers([
      for (final c in _saved)
        if (c.id != id) c,
    ]);
    // Model first: it watches the connection and would recreate it.
    ref
      ..invalidate(ledControllerModelProvider(id))
      ..invalidate(framesProvider(id))
      ..invalidate(ledControllerConnectionProvider(id))
      ..invalidate(registerConnectionProvider(id));
  }
}

/// The last known Screen Layout of an LED Controller; the LED Controller
/// stays authoritative.
///
/// shortcut: demo layout only; reading it follows with #39.
@Riverpod(keepAlive: true)
List<Screen> screenLayout(Ref ref, String ledControllerId) =>
    ledControllerId == demoLedController.id ? demoScreenLayout : const [];

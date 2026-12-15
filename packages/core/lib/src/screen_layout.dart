import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'demo.dart';
import 'model.dart';

part 'screen_layout.g.dart';

/// The LED Controllers of the Project.
///
/// shortcut: only the demo LED Controller until discovery (#6).
@Riverpod(keepAlive: true)
List<LedController> ledControllers(Ref ref) => const [demoLedController];

/// The last known Screen Layout of an LED Controller; the LED Controller
/// stays authoritative.
///
/// shortcut: demo layout only; reading it follows with #39.
@Riverpod(keepAlive: true)
List<Screen> screenLayout(Ref ref, String ledControllerId) =>
    ledControllerId == demoLedController.id ? demoScreenLayout : const [];

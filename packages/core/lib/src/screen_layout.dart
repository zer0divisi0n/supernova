import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'demo.dart';

part 'screen_layout.g.dart';

/// The hardware box the app connects to and that drives the LED wall.
typedef LedController = ({String id, String name, String model});

/// A Receiving Card: where it sits in the Chain and which pixels it drives.
typedef ReceivingCard = ({
  int output,
  int card,
  int x,
  int y,
  int width,
  int height,
});

/// A physical unit of the LED wall with its active Receiving Card.
typedef Cabinet = ({String cabinetType, ReceivingCard receivingCard});

/// A display area configured on an LED Controller, made of Cabinets.
typedef Screen = ({String name, List<Cabinet> cabinets});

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

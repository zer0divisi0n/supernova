// The in-memory demo LED Controller (#56): the app runs on it until real
// connections exist, behind the same providers.
import 'package:supernova_protocol/supernova_protocol.dart';

import 'model.dart';
import 'registers.dart';

const LedController demoLedController = (
  id: 'demo',
  name: 'Demo',
  model: 'VX1000 Pro',
);

/// One Screen of 2 × 2 Cabinets, chained on Output 1.
final List<Screen> demoScreenLayout = [
  (
    name: 'Main',
    cabinets: [
      for (var card = 0; card < 4; card++)
        (
          cabinetType: 'Demo 500 × 500',
          receivingCard: (
            output: 0,
            card: card,
            x: card % 2 * 128,
            y: card ~/ 2 * 128,
            width: 128,
            height: 128,
          ),
        ),
    ],
  ),
];

/// The demo's register memory: the device ID, full brightness.
DemoTransport demoTransport() => DemoTransport(
  registers: {
    deviceIdRegister: [0x01, 0x27],
    brightnessRegister: [0xFF],
  },
);

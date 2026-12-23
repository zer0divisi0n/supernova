// Identifies the model of an LED Controller from its family and hardware
// IDs. Tables after NovaMac (MIT, see THIRD_PARTY_NOTICES.md), which lists
// only models it confirmed on hardware; none is confirmed by us yet (#2).
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supernova_protocol/supernova_protocol.dart';

import 'connection.dart';
import 'connection_state.dart';
import 'log.dart';
import 'registers.dart';

part 'controller_model.g.dart';

/// Model name and number of Outputs, null when unknown; the IDs identify
/// unknown models.
typedef ControllerModel = ({
  String? name,
  int? outputs,
  int family,
  int hardware,
});

const _byHardware = {0xF639: 'MCTRL300'};

const _byFamily = {
  0x622B: 'VX1000 Pro',
  0x622C: 'VX2000 Pro',
  0x1113: 'MEE410',
  0x7B48: 'H Series',
  0x9620: 'TB30',
};

/// Outputs per model: NovaMac's table, taken from NovaStar's specifications.
const _outputs = {
  'VX1000 Pro': 10,
  'VX2000 Pro': 20,
  'MCTRL300': 2,
  'MEE410': 24,
  'H Series': 20,
  'TB30': 1,
};

ControllerModel identifyModel({required int family, required int hardware}) {
  final name = _byHardware[hardware] ?? _byFamily[family];
  return (
    name: name,
    outputs: _outputs[name],
    family: family,
    hardware: hardware,
  );
}

/// The model of a connected LED Controller; null while not connected.
/// Read only; Riverpod does not retry it.
@Riverpod(keepAlive: true, retry: noRetry)
Future<ControllerModel?> ledControllerModel(
  Ref ref,
  String ledControllerId,
) async {
  final provider = ledControllerConnectionProvider(ledControllerId);
  final online = ref.watch(
    provider.select((state) => state is Connected || state is Degraded),
  );
  if (!online) return null;
  final connection = ref.read(provider.notifier);
  Future<int> readId(int register) async {
    final data = (await connection.send(
      RegisterTarget.ledController,
      RegisterRead(register, 2),
    )).data;
    if (data.length != 2) throw FormatException('ID of ${data.length} bytes');
    return data[0] | data[1] << 8;
  }

  final int family;
  try {
    family = await readId(familyIdRegister);
  } on Object catch (e) {
    ref
        .read(logProvider.notifier)
        .warning(ledControllerId, 'Model not read', error: e);
    rethrow;
  }
  // The hardware ID is only needed when the family is unknown (MCTRL300);
  // not every LED Controller answers it, and a timeout would count as a
  // missed answer.
  var hardware = 0;
  if (!_byFamily.containsKey(family)) {
    try {
      hardware = await readId(hardwareIdRegister);
    } on Object {
      hardware = 0;
    }
  }
  return identifyModel(family: family, hardware: hardware);
}

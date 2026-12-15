// Hardware check (#2): which TCP port answers, and does the frame layout hold
// on a real LED Controller. Every frame is kept as a Capture (#30).
import 'package:supernova_protocol/supernova_protocol.dart';

import 'catalog.dart';
import 'registers.dart';

/// Result of reading the device ID on one port.
typedef PortProbe = ({
  int port,
  List<int>? deviceId,
  Object? error,
  Capture capture,
});

/// Reads the device ID over TCP [port]. Read only.
Future<PortProbe> probePort(String host, int port) async {
  final transport = CapturingTransport(TcpTransport(host: host, port: port));
  final connection = LocalConnection(transport);
  try {
    await connection.connect();
    final step = deviceCommand('readDeviceId').resolve(const {}).single;
    final response = await connection.send(step.target, step.access);
    return (
      port: port,
      deviceId: response.data,
      error: null,
      capture: transport.capture,
    );
  } on Object catch (error) {
    return (
      port: port,
      deviceId: null,
      error: error,
      capture: transport.capture,
    );
  } finally {
    connection.close();
  }
}

/// Result of the brightness check; `null` values were not reached.
typedef BrightnessCheck = ({
  List<int>? snapshot,
  List<int>? afterWrite,
  List<int>? restored,
  Object? error,
  Capture capture,
});

/// Reads the brightness as Snapshot, writes [percent] once, reads it back,
/// restores the Snapshot and reads again. Never writes if the Snapshot
/// cannot be read; nothing is retried.
///
/// Call only after the user allowed this write to the LED Controller.
Future<BrightnessCheck> checkBrightness(
  String host,
  int port, {
  required int percent,
}) async {
  final transport = CapturingTransport(TcpTransport(host: host, port: port));
  final connection = LocalConnection(transport);
  const cards = RegisterTarget.allReceivingCards;
  const read = RegisterRead(brightnessRegister, 1);
  List<int>? snapshot;
  List<int>? afterWrite;
  List<int>? restored;
  var written = false;
  Object? error;
  try {
    await connection.connect();
    snapshot = (await connection.send(cards, read)).data;
    final step = deviceCommand('setBrightness')
        .resolve({'percent': percent})
        .single;
    written = true;
    await connection.send(step.target, step.access);
    afterWrite = (await connection.send(cards, read)).data;
  } on Object catch (e) {
    error = e;
  }
  if (written && snapshot != null) {
    try {
      await connection.send(cards, RegisterWrite(brightnessRegister, snapshot));
      restored = (await connection.send(cards, read)).data;
    } on Object catch (e) {
      error ??= e;
    }
  }
  connection.close();
  return (
    snapshot: snapshot,
    afterWrite: afterWrite,
    restored: restored,
    error: error,
    capture: transport.capture,
  );
}

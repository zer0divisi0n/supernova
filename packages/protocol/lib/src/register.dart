/// Where a register frame goes: frame bytes 5–9.
final class RegisterTarget {
  const RegisterTarget({
    required this.destination,
    required this.deviceType,
    required this.output,
    required this.card,
  });

  /// The Sending Card of the LED Controller itself.
  static const ledController = RegisterTarget(
    destination: 0x00,
    deviceType: 0x00,
    output: 0x00,
    card: 0x0000,
  );

  /// Broadcast to every Receiving Card on every Output.
  static const allReceivingCards = RegisterTarget(
    destination: 0xFF,
    deviceType: 0x01,
    output: 0xFF,
    card: 0xFFFF,
  );

  /// `0xFF` broadcast, `0x00` LED Controller.
  final int destination;

  /// `0x00` Sending Card, `0x01` Receiving Card.
  final int deviceType;

  /// 0-based Output, `0xFF` all.
  final int output;

  /// 0-based position in the Chain, `0xFFFF` all.
  final int card;

  @override
  bool operator ==(Object other) =>
      other is RegisterTarget &&
      other.destination == destination &&
      other.deviceType == deviceType &&
      other.output == output &&
      other.card == card;

  @override
  int get hashCode => Object.hash(destination, deviceType, output, card);

  @override
  String toString() => 'RegisterTarget($destination/$deviceType/$output/$card)';
}

/// What a register frame does: read or write one register.
sealed class RegisterAccess {
  const RegisterAccess(this.register);

  final int register;
}

final class RegisterRead extends RegisterAccess {
  const RegisterRead(super.register, this.length);

  /// Number of bytes expected in the response.
  final int length;

  @override
  bool operator ==(Object other) =>
      other is RegisterRead &&
      other.register == register &&
      other.length == length;

  @override
  int get hashCode => Object.hash(register, length);

  @override
  String toString() =>
      'RegisterRead(0x${register.toRadixString(16).padLeft(8, '0')}, $length)';
}

final class RegisterWrite extends RegisterAccess {
  const RegisterWrite(super.register, this.data);

  final List<int> data;

  @override
  bool operator ==(Object other) =>
      other is RegisterWrite &&
      other.register == register &&
      _sameBytes(other.data, data);

  @override
  int get hashCode => Object.hash(register, Object.hashAll(data));

  @override
  String toString() =>
      'RegisterWrite(0x${register.toRadixString(16).padLeft(8, '0')}, $data)';
}

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

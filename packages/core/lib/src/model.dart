// The Screen Layout model: what an LED Controller drives.

/// How the app reaches an LED Controller.
sealed class Endpoint {
  const Endpoint();
}

/// The in-memory demo LED Controller.
final class DemoEndpoint extends Endpoint {
  const DemoEndpoint();

  @override
  bool operator ==(Object other) => other is DemoEndpoint;

  @override
  int get hashCode => (DemoEndpoint).hashCode;

  @override
  String toString() => 'demo';
}

/// Register frames over TCP.
final class TcpEndpoint extends Endpoint {
  const TcpEndpoint(this.host, this.port);

  final String host;
  final int port;

  @override
  bool operator ==(Object other) =>
      other is TcpEndpoint && other.host == host && other.port == port;

  @override
  int get hashCode => Object.hash(host, port);

  @override
  String toString() => '$host:$port';
}

/// The hardware box the app connects to and that drives the LED wall. Its
/// model is read after connecting (ledControllerModelProvider).
typedef LedController = ({String id, String name, Endpoint endpoint});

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

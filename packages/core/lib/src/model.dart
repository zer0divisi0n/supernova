// The Screen Layout model: what an LED Controller drives.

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

# Development without hardware: Capture replay, demo, mock

Only one LED Controller (VX1000 Pro) is available, and not always. Most
development and all automated tests therefore run without hardware: Capture
replay reproduces recorded conversations, an in-memory demo LED Controller
sits behind the real providers, and a mock LED Controller answers over real
TCP. The protocol layout and registers come from official examples and
NovaMac and stay marked unconfirmed until the hardware check (#2) has
captured real answers, which then become replay test data.

## Consequences

- The mock only mirrors our assumptions; it cannot confirm the protocol.

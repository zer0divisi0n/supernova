# Architecture

Supernova configures, monitors and controls LED walls through NovaStar LED
Controllers. One Flutter codebase serves macOS, Windows, Linux, iPad and
Android. Domain terms are defined in [CONTEXT.md](CONTEXT.md); the reasons
behind the shape below are in [docs/adr](docs/adr).

## Layers and packages

Three layers; dependencies only point down. Each layer is its own package in
a pub workspace, and a forbidden dependency fails analysis and CI
([ADR 0004](docs/adr/0004-layers-as-packages.md)).

```
app                  Flutter, forui, flutter_riverpod      UI
 │  imports only
 ▼
packages/core        pure Dart + riverpod                  logic
 │  imports
 ▼
packages/protocol    pure Dart, no Flutter, no Riverpod    communication
```

| Package | Holds | May depend on |
| --- | --- | --- |
| `packages/protocol` (`supernova_protocol`) | Codec (the only code that knows bytes, serial numbers and checksums), transports (TCP, Capture replay, in-memory demo), request queue, connection isolate, Capture | nothing of ours |
| `packages/core` (`supernova_core`) | Command catalog, connection state machine, Riverpod providers for LED Controllers, Screen Layout, Level, Live Mode, Project file, log, frames, integrity and secrets | `supernova_protocol` |
| `app` (`supernova`) | Shell, sections, base widgets, ARB texts, platform glue (app support paths, keychain, crash reports) | `supernova_core` only |

The boundary is enforced twice:

- `depend_on_referenced_packages` is an analyzer error: a package can only
  import what its pubspec declares.
- `tool/check_layers.dart` allows `core` and `protocol` only the dependencies
  on its allowlist, forbids `protocol` for the app, and scans the pure
  packages for `dart:ui`. CI runs it.

The app sees protocol types (errors, `Capture`) only through core's
re-exports.

## From a Command to the wire

```
command catalog (core)          DeviceCommand: steps as data, no bytes
   │ resolve(inputs)            → (RegisterTarget, RegisterAccess) per step
   ▼
LedControllerConnection (core)  send(): state machine, logging, never retries
   │
   ▼
RegisterConnection (protocol)   IsolateConnection: own isolate per connection
   │                            LocalConnection: current isolate (demo, tests)
   ▼
RequestQueue (protocol)         one open request, priorities, rate limit
   │ Codec.encode               → frame with serial number and checksum
   ▼
Transport (protocol)            TCP · Capture replay · in-memory demo
```

- **Command catalog** (`core/lib/src/catalog.dart`): every Command is
  described once as data: id, translation key, priority, Level, risk,
  parameters and steps. Device Commands go to LED Controllers or Receiving
  Cards; App Commands act inside the app. Registers are named in
  `registers.dart`, each marked with its source and as unconfirmed until the
  hardware check (#2).
- **Codec** (`protocol/lib/src/codec.dart`): request frame `55 AA`, response
  `AA 55`; checksum = sum of bytes from byte 2 through the data + `0x5555`,
  16 bit little endian. The codec checks a response's header, length and
  checksum; the queue checks its serial number and ack, and a non-zero ack
  fails as `RequestRejected`.
- **Queue** (`protocol/lib/src/queue.dart`): exactly one open request per
  connection; real-time before operation before monitoring; a waiting
  real-time value of the same Command is replaced; at most one real-time send
  per 100 ms; monitoring can be paused; 2 s timeout. Failures are reported,
  never retried ([ADR 0006](docs/adr/0006-confirm-snapshot-never-retry.md)).
- **Isolate** (`connection_isolate.dart`, `isolate_connection.dart`):
  transport and queue of a TCP connection run in their own isolate, spawned
  on connect; a crashed isolate fails its open calls and is replaced on the
  next connect
  ([ADR 0005](docs/adr/0005-isolate-and-queue-per-connection.md)).
- **Transports**: `TcpTransport` (port still open: 5200 or 15200, #2),
  `ReplayTransport` for Captures, `DemoTransport` (in-memory register memory).
  USB serial (#4, #28) and the VX web API (#27) follow.

## Connections

`LedControllerConnection` (one keep-alive provider per LED Controller) runs a
pure state machine (`connection_state.dart`):

```
Disconnected ─connect→ Connecting ─ok→ Connected ⇄ Degraded (timeouts)
                           │fail          │dropped     │dropped or 3 timeouts
                           ▼              ▼            ▼
                         Lost ──after back-off (1 s … 30 s)──→ Connecting
any state ─disconnect→ Disconnected
```

A heartbeat reads the family ID every 5 s at monitoring priority. Only the
connection is retried; requests never are. After connecting,
`ledControllerModelProvider` reads the family ID (and the hardware ID if the
family is unknown) and names the model and its Outputs from tables taken from
NovaMac.

## State

Riverpod 3 carries the whole app state
([ADR 0003](docs/adr/0003-riverpod-for-all-state.md)):

- Logic providers live in `core` (generated with `riverpod_generator`);
  `app` adds only UI state.
- Connection, log and frame providers are keep-alive, so they run whether
  or not a view is visible; later monitoring providers follow the same rule.
- Writes are never part of a provider build; Riverpod's own retry is off for
  connection providers.
- Tests override providers with Capture replay, the in-memory demo or memory
  stores.

## Project, diagnostics, secrets

- **Project file** (`project.json` in the app support folder): LED
  Controllers added by IP, language and theme; schema version and migration
  chain; atomic writes; a broken file is set aside, a newer one is never
  overwritten ([ADR 0010](docs/adr/0010-project-file-never-overwrite.md)).
- **Diagnostics**: a structured log (memory and `logs/supernova.log`), the
  newest frames of every connection as Captures, local crash reports in
  `crashes/`; shown at Level Expert; nothing is sent anywhere.
- **Integrity and secrets**: SHA-256 manifests and encrypted-only Update
  Sources for downloads; credentials and PIN hashes in the operating system's
  secure storage, never in the Project file
  ([ADR 0012](docs/adr/0012-secrets-in-keychain-pins-as-hashes.md)).

## Safety rules

From [CLAUDE.md](CLAUDE.md), with their state today:

| Rule | State |
| --- | --- |
| Every write runs only after user confirmation | Dialog exists (`confirmWrite`, flash variant with typed word); the gate in front of writes follows with #11 |
| A Snapshot is taken before every write | Follows with #33 (the hardware check already does it) |
| Writes are never retried automatically | Enforced: queue and connection never retry |
| Flash only at Level Expert with a typed word | Dialog variant exists; flash Commands follow (#20) |
| Automated tests use Capture replay or the demo; real writes only with explicit permission in the session | Enforced by practice; the hardware check asks for a typed `WRITE` |
| Every register not confirmed on an LED Controller is marked | Every Device Command has `confirmed: false` until #2 |

## Testing without hardware

- **Capture replay** (`ReplayTransport`): replays recorded conversations;
  Captures come from the hardware check and the debug view.
- **In-memory demo** (`DemoTransport`): the demo LED Controller in the app
  and in tests.
- **Loopback fake** (`serveLedController`) and the **mock LED Controllers**
  (`dart run supernova_protocol:mock_led_controller`) for real TCP; with
  `--config` a JSON file describes several, with model, Receiving Cards per
  Output and faults (`packages/protocol/mocks/example.json`).
- **Hardware check** (`dart run supernova_core:hardware_check`): the bridge
  to the VX1000 Pro (#2).

Platform build prerequisites are listed in the [README](README.md).

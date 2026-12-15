# supernova

Flutter app for configuring and controlling NovaStar LED Controllers, modelled on [NovaMac](https://github.com/maneak07/NovaMac) (MIT).
Platforms: macOS, Windows, Linux, iPad, Android. Test hardware: VX1000 Pro.

## Planning

- Everything in this project is written in English: code, issues, docs.
- Domain terms are defined in `CONTEXT.md`; use them in code, issues and docs.
- Tasks, checklists and milestones live in the GitHub issues; read the issue in full before working on it. Board: https://github.com/users/zer0divisi0n/projects/3
- Analysis, data model and all decisions: https://claude.ai/artifact/29mBDG4JQkg4vgZyVmTVK1 (analysis doc)
- Order: M0 Foundations → M1 Service read → M2 Service RAM → M3 Service Flash → M4 Live Mode → M5 Release; later M6 Extensions (USB, MCTRL, downloadable language packs) and M7 NCP Cabinet Files.
- Git flow: `dev` → `main` → `release`. One branch per issue from `dev`, pull request back to `dev`. Tested state goes by pull request from `dev` to `main`, published versions from `main` to `release`.

## Technical basis

- Flutter 3.47 or later. App ID `com.thedino.supernova`, display name Supernova.
- Routing with `go_router`. Until the protocol exists, the app runs on an in-memory demo LED Controller behind the same Riverpod providers the real one will use (#56).
- UI with [forui](https://forui.dev), version pinned (pre-1.0; upgrade deliberately). Dark theme by default, light optional.
- Code generation with `riverpod_generator` + `build_runner`; models as Dart 3 sealed classes and records, no `freezed`.
- Lints: `flutter_lints` plus an import rule that enforces the layer boundaries (#47).
- State management with Riverpod 3 (#45). Riverpod represents the whole app state: the logic (`core`) uses the pure Dart package `riverpod`, the app uses `flutter_riverpod`. Codec and transports (`protocol`) stay free of Riverpod because they run in their own isolate; their messages feed providers in the logic. `core` and `protocol` are free of Flutter and forui.
- Writes run only through explicit method calls after confirmation and Snapshot, never retried automatically. Riverpod 3 retries failed providers by default, so a write is never part of a provider build.
- Monitoring and alarm providers in `core` stay alive regardless of whether a view is visible (Riverpod 3 pauses listeners of invisible widgets).

## Architecture

Three layers, dependencies only point down: **UI → logic → communication**. Riverpod providers carry the state in logic and UI.

- **Logic** holds the command catalog. Each Command is described exactly once, as data without bytes and without a connection. Two kinds: **Device Commands** (to LED Controllers and Receiving Cards) and **App Commands** (discover LED Controllers, connect, choose transport, update Screen Layout, change Level, Arm).
- **Codec** is the only place that knows bytes, serial number and checksum.
- **Transports** (TCP, USB serial, Web API, Capture replay) send finished frames behind one shared interface. Each platform offers only the transports it supports (iPad: no USB serial).
- Communication runs in its own isolate. Exactly one open request per connection. Priority: real-time → operation → monitoring. A pending real-time value of the same Command is replaced; at most ~10 sends/s.
- UI texts come from translation keys in ARB files (`en`, `de`); English is the default language and the fallback, German is selectable in settings. The `label` in the command catalog is a key too.

## Protocol (register frame, identical over TCP and serial)

Request `55 AA`, response `AA 55`; exactly one response per request.

| Byte | Field |
| --- | --- |
| 0–1 | Header |
| 2 | Ack/status |
| 3 | Serial number |
| 4 / 5 | Source (`FE`) / destination (`FF` broadcast, `00` LED Controller) |
| 6 | Device type (`00` Sending Card, `01` Receiving Card) |
| 7 | Output (`FF` all) |
| 8–9 | Card index, LE (`FFFF` all) |
| 10 | `00` read, `01` write |
| 11 | Reserved |
| 12–15 | Register, LE |
| 16–17 | Data length, LE |
| 18… | Data, then checksum LE |

Checksum = sum of bytes from byte 2 through the last data byte + `0x5555`, 16 bit.
This layout was reconstructed from the official examples and is not yet confirmed on an LED Controller (#2). TCP port 5200 (NovaMac) vs. 15200 (official docs) is open.

Test vectors from the official "VX Pro Series Control Protocol":

- Brightness 100 %: `55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b` (value = percent × 255 / 100, rounded down)
- Load preset 1: `55 aa 00 00 fe 00 00 00 00 00 01 00 00 01 51 13 01 00 00 ba 56`
- Read device ID (TCP): `55 aa 00 00 fe 00 00 00 00 00 00 00 02 00 00 00 02 00 57 56`
- Brightness response OK: `aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 54 5a`

Known registers: brightness `0x02000001`, preset `0x13510100`, black screen `0x02000100`, test pattern `0x02000101`, freeze `0x02000102`, mapping `0x01000088`. Mark every register that is not yet confirmed on an LED Controller.

## Safety rules

- Every write to LED Controllers or Receiving Cards runs only after user confirmation, and a Snapshot is taken before every write. Flash commands exist only at Level Expert, with a typed confirmation word.
- Automated tests run against the Capture replay transport. Writing Device Commands go to the real VX1000 Pro only when the user explicitly allows it in the session.
- Code taken from NovaMac keeps its attribution (MIT). The project is independent and not affiliated with NovaStar.

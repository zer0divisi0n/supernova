# Supernova

Configure, monitor and control LED walls through NovaStar LED Controllers.
One Flutter app for macOS, Windows, Linux, iPad and Android, modelled on
[NovaMac](https://github.com/maneak07/NovaMac).

> **Independent project.** Supernova is not affiliated with, endorsed by or
> sponsored by NovaStar. NovaStar is a trademark of its owner.

## Status

Early development (milestone M0 Foundations). The app runs on an in-memory
demo LED Controller; no LED Controller has been tested yet.

## Development

Requires Flutter 3.50 or later (forui 0.28). Platform build prerequisites:

- Windows: Developer Mode (plugin symlinks) and the Visual Studio component
  "C++ ATL for latest build tools" (keychain plugin)
- Linux: `libsecret-1-dev` (keychain plugin)
- macOS: the Keychain Sharing capability when signing (#23)

```sh
flutter pub get
(cd packages/core && dart run build_runner build)   # generated code
(cd app && dart run build_runner build && flutter gen-l10n)
dart run tool/check_layers.dart   # layer boundaries
flutter analyze
dart test test && (cd packages/protocol && dart test) && (cd packages/core && dart test)
(cd app && flutter test)
(cd app && flutter run)
```

### Mock LED Controllers

Without hardware, the app connects to mock LED Controllers over TCP. They
answer the way we assume a VX1000 Pro does; the hardware check (#2) stays the
reference.

```sh
# One VX1000 Pro on 127.0.0.1:5200
dart run supernova_protocol:mock_led_controller

# Several LED Controllers from a file, each on its own port
dart run supernova_protocol:mock_led_controller --config packages/protocol/mocks/example.json

# Reachable from other devices (phone, iPad) on the network
dart run supernova_protocol:mock_led_controller --config packages/protocol/mocks/example.json --address 0.0.0.0
```

In the app, add an LED Controller with host `127.0.0.1` (Android emulator:
`10.0.2.2`, other devices: this computer's IP) and the mock's port. The
example file starts a VX1000 Pro on 5200, a VX2000 Pro on 5201 and a faulty
MCTRL300 on 5202.

A configuration lists LED Controllers; everything but `name` and `port` is
optional:

```json
{
  "ledControllers": [
    {
      "name": "Stage VX1000 Pro",
      "port": 5200,
      "familyId": "622B",
      "hardwareId": "0000",
      "receivingCards": [4, 4, 2],
      "registers": {"02000001": "FF"},
      "faults": {"delayMs": 300, "noAnswer": 0.1, "rejectWrites": true}
    }
  ]
}
```

| Field | Meaning |
| --- | --- |
| `familyId`, `hardwareId` | Model as 16-bit hex IDs (default VX1000 Pro: `622B`) |
| `receivingCards` | Receiving Cards per Output; reads to other cards get no answer |
| `registers` | Register values in hex, e.g. brightness `02000001` = `FF` |
| `faults.delayMs` | Delay before every answer |
| `faults.noAnswer` | Share of requests (0–1) that get no answer |
| `faults.rejectWrites` | Writes are answered with a non-zero ack |

The hardware check runs against a mock the same way:
`dart run supernova_core:hardware_check --host 127.0.0.1`.

Structure: [ARCHITECTURE.md](ARCHITECTURE.md). Domain terms: [CONTEXT.md](CONTEXT.md).
Decisions and their reasons: [docs/adr](docs/adr).

## Releases

A tag `v1.2.3` on the `release` branch runs `.github/workflows/release.yml`:
it builds Windows, macOS, Linux and Android, signs what it has secrets for
and attaches the builds to a draft GitHub Release. Without secrets the
Windows, macOS and Linux builds are unsigned and Android is skipped.

| Platform | Repository secrets |
| --- | --- |
| Windows | `WINDOWS_CERTIFICATE` (base64 PFX), `WINDOWS_CERTIFICATE_PASSWORD` |
| macOS | `MACOS_CERTIFICATE` (base64 P12 of the Developer ID Application certificate), `MACOS_CERTIFICATE_PASSWORD`, `MACOS_SIGNING_IDENTITY`, `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_APP_PASSWORD` (app-specific password for notarisation) |
| Android | `ANDROID_KEYSTORE` (base64 JKS), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` |

The app checks GitHub Releases for a newer version only if the user turns it
on in Settings.

## License

MIT, see [LICENSE](LICENSE). Parts are based on NovaMac (MIT), see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

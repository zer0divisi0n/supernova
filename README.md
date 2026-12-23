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
dart run supernova_protocol:mock_led_controller --config packages/protocol/mocks/example.json
```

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

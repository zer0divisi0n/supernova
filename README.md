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

Structure: [ARCHITECTURE.md](ARCHITECTURE.md). Domain terms: [CONTEXT.md](CONTEXT.md).
Decisions and their reasons: [docs/adr](docs/adr).

## License

MIT, see [LICENSE](LICENSE). Parts are based on NovaMac (MIT), see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

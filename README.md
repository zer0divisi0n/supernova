# Supernova

Configure, monitor and control LED walls through NovaStar LED Controllers.
One Flutter app for macOS, Windows, Linux, iPad and Android, modelled on
[NovaMac](https://github.com/maneak07/NovaMac).

> **Independent project.** Supernova is not affiliated with, endorsed by or
> sponsored by NovaStar. NovaStar and its product names are trademarks of
> their respective owners.

## Status

Early development (milestone M0 Foundations). The app runs on an in-memory
demo LED Controller; no LED Controller has been tested yet.

## Development

Requires Flutter 3.47 or later.

```sh
flutter pub get
dart run tool/check_layers.dart   # layer boundaries
flutter analyze
dart test test && (cd packages/protocol && dart test) && (cd packages/core && dart test)
(cd app && flutter test && flutter run)
```

Structure, domain terms and decisions: `CLAUDE.md`, `CONTEXT.md`.

## License

MIT, see [LICENSE](LICENSE). Parts are based on NovaMac (MIT), see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

# Riverpod 3 for the whole state, pure Riverpod in core

All state, in logic and UI, lives in Riverpod 3 providers. The logic package
uses the pure Dart `riverpod` package so it can be tested with
`ProviderContainer` and without Flutter; the app uses `flutter_riverpod` and
adds only UI state. Providers are generated with `riverpod_generator`; models
are Dart 3 sealed classes and records, not `freezed`.

## Considered Options

- Bloc or plain `ChangeNotifier`: no single way to test logic without
  Flutter and to override a connection with a Capture replay in tests.

## Consequences

- Riverpod 3 retries failed providers by default, so writes are never part of
  a provider build and retry is switched off for connection providers.
- Riverpod 3 pauses listeners of invisible widgets, so monitoring and
  connection providers are keep-alive.

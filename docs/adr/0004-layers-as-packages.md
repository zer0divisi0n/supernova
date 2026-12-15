# Layer boundaries as packages, checked in CI

UI → logic → communication must only depend downwards, and the communication
layer must stay free of Flutter and Riverpod because it runs in its own
isolate. A rule in a document is broken eventually, so each layer is a
package in a pub workspace (`app`, `packages/core`, `packages/protocol`).
`depend_on_referenced_packages` is an analyzer error, and
`tool/check_layers.dart` allows the pure packages only an allowlist of
dependencies, keeps the app away from `protocol` and scans for `dart:ui`.

## Consequences

- A new dependency in `core` or `protocol` is a deliberate change of the
  allowlist in the same commit.
- The app reaches protocol types (errors, `Capture`) only through core's
  re-exports.

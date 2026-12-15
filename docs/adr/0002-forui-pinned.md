# forui as UI kit, pinned version

The app uses [forui](https://forui.dev) for a consistent, dense desktop-style
UI with a neutral dark theme by default. forui is pre-1.0 and changes its API
between minor versions (e.g. `FDialog` lost its built-in layout in 0.27), so
the version is pinned exactly in `app/pubspec.yaml` and upgraded deliberately.
The theme was generated with the forui CLI into `app/lib/theme/`, the place to
customise it.

## Consequences

- forui needs Flutter 3.47 or later and depends on `material_ui`; the app
  uses `MaterialApp` underneath.

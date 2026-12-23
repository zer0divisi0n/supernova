# Flutter for all five platforms

Supernova targets macOS, Windows, Linux, iPad and Android; NovaMac, the model,
is macOS-only SwiftUI. We build one Flutter codebase: UI, logic and codec are
identical everywhere and only transports differ per platform (TCP everywhere,
USB serial on desktop and Android, none on iPad, where iOS gives third-party
apps no general USB serial access). Web is not a target.

## Considered Options

- Native apps per platform: five UIs for a small team.
- Porting NovaMac's Swift code: limited to Apple platforms.

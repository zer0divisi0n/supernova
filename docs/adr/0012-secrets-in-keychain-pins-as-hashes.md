# Secrets in the OS keychain, PINs only as hashes

Credentials (FTP/WebDAV, VX web interface) and PINs must not end up in the
Project file, which users export and share. They live in the operating
system's secure storage (Keychain on macOS and iPad, DPAPI on Windows,
Keystore on Android, libsecret on Linux), and PINs are stored only as salted
PBKDF2-SHA256 hashes in a versioned format that fails closed.

## Consequences

- A 4–6 digit PIN stays guessable from its hash; the secure storage keeps
  the hash private, and rate limiting belongs to the PIN prompt (#32).
- Building on Windows needs the Visual Studio ATL component, on Linux
  `libsecret`.

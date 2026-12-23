# Cabinet Library from a versioned Update Source, verified and offline

Cabinet Files differ per Cabinet Type and version, and sites often have no
internet. The Cabinet Library is filled from an Update Source: a directory
tree over FTPS or WebDAV over HTTPS with files per version, later also
language packs. All versions stay selectable offline, local files are never
overwritten, and a mismatching Receiving Card gets a warning. Every download
is checked against a manifest with size and SHA-256; a damaged file is never
used. Transfer is encrypted only; credentials live in the keychain.

## Consequences

- The manifest detects corruption, not tampering: whoever can write to the
  Update Source can change a file and its checksum together. Signing the
  manifest is open (#35).
- The exact layout of the Update Source is still open (#35).

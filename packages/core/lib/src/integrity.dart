// Integrity of downloaded files (#51): every file from the Update Source
// (Cabinet Library, language packs, NCP) is checked against a manifest with
// SHA-256 checksums; a damaged file is never used.
import 'dart:convert';

import 'package:crypto/crypto.dart';

String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

enum IntegrityFailure { notListed, wrongSize, wrongChecksum }

final class IntegrityError implements Exception {
  const IntegrityError(this.path, this.reason);

  final String path;
  final IntegrityFailure reason;

  @override
  String toString() => 'IntegrityError: $path ${reason.name}';
}

typedef ManifestEntry = ({int size, String sha256});

/// The list of files an Update Source offers, with size and checksum.
final class Manifest {
  const Manifest(this.files);

  /// Throws [FormatException] for anything that is not a valid manifest.
  factory Manifest.decode(String json) {
    try {
      final map = jsonDecode(json) as Map<String, Object?>;
      if (map['schemaVersion'] != _schemaVersion) {
        throw FormatException('Manifest version ${map['schemaVersion']}');
      }
      return Manifest({
        for (final file in (map['files'] as List).cast<Map>())
          file['path'] as String: (
            size: file['size'] as int,
            sha256: _checksum(file['sha256'] as String),
          ),
      });
    } on FormatException {
      rethrow;
    } on Object catch (error) {
      throw FormatException('Not a manifest: $error');
    }
  }

  static const _schemaVersion = 1;

  final Map<String, ManifestEntry> files;

  /// Throws [IntegrityError] unless [bytes] are exactly the file listed
  /// under [path].
  void verify(String path, List<int> bytes) {
    final entry = files[path];
    if (entry == null) throw IntegrityError(path, IntegrityFailure.notListed);
    if (bytes.length != entry.size) {
      throw IntegrityError(path, IntegrityFailure.wrongSize);
    }
    if (sha256Hex(bytes) != entry.sha256) {
      throw IntegrityError(path, IntegrityFailure.wrongChecksum);
    }
  }
}

String _checksum(String hex) {
  if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(hex)) {
    throw FormatException('Not a SHA-256 checksum: $hex');
  }
  return hex.toLowerCase();
}

/// Update Sources are only used over encrypted transfer: HTTPS, FTPS or
/// WebDAV over HTTPS.
bool isEncryptedSource(Uri uri) =>
    const {'https', 'ftps', 'davs'}.contains(uri.scheme.toLowerCase());

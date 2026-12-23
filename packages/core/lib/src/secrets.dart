// Secrets (#51): credentials (FTP/WebDAV, VX web interface) and PIN hashes
// live in the operating system's keychain, never in the Project file. PINs
// are stored only as salted hashes.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secrets.g.dart';

/// Where secrets are kept; the app backs it with the OS keychain.
abstract interface class SecretStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

/// In memory; for tests and until the app opens its keychain store.
final class MemorySecretStore implements SecretStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

/// The app overrides this with its keychain store.
@Riverpod(keepAlive: true)
SecretStore secretStore(Ref ref) => MemorySecretStore();

/// PBKDF2 with HMAC-SHA256 (RFC 8018).
Uint8List pbkdf2Sha256(
  List<int> password,
  List<int> salt,
  int iterations,
  int length,
) {
  final hmac = Hmac(sha256, password);
  final result = BytesBuilder();
  for (var block = 1; result.length < length; block++) {
    var u = hmac.convert([
      ...salt,
      block >> 24 & 0xFF,
      block >> 16 & 0xFF,
      block >> 8 & 0xFF,
      block & 0xFF,
    ]).bytes;
    final t = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < t.length; j++) {
        t[j] ^= u[j];
      }
    }
    result.add(t);
  }
  return Uint8List.sublistView(result.toBytes(), 0, length);
}

const _pinFormat = 'pbkdf2-sha256';
const _hashLength = 32;
const _minSalt = 16;

/// Iterations accepted from a stored hash: enough to slow guessing, few
/// enough that a manipulated value cannot freeze the app.
const _minIterations = 10000;
const _maxIterations = 10000000;

/// A salted hash of [pin] to store instead of the PIN:
/// `pbkdf2-sha256$<iterations>$<salt>$<hash>`. A 4–6 digit PIN stays
/// guessable from its hash; the keychain keeps the hash itself private.
String hashPin(String pin, {int iterations = 100000, Random? random}) {
  if (iterations < _minIterations || iterations > _maxIterations) {
    throw RangeError.range(iterations, _minIterations, _maxIterations);
  }
  final source = random ?? Random.secure();
  final salt = List<int>.generate(16, (_) => source.nextInt(256));
  final hash = pbkdf2Sha256(utf8.encode(pin), salt, iterations, _hashLength);
  return '$_pinFormat\$$iterations\$${base64.encode(salt)}\$'
      '${base64.encode(hash)}';
}

/// Whether [pin] matches [stored]. Fails closed: unknown formats, short
/// salts or hashes and iteration counts out of range never match. Takes
/// about 0.2 s; call it off the UI isolate (e.g. `Isolate.run`).
bool verifyPin(String pin, String stored) {
  final parts = stored.split(r'$');
  if (parts.length != 4 || parts[0] != _pinFormat) return false;
  final iterations = int.tryParse(parts[1]);
  if (iterations == null ||
      iterations < _minIterations ||
      iterations > _maxIterations) {
    return false;
  }
  final List<int> salt;
  final List<int> expected;
  try {
    salt = base64.decode(parts[2]);
    expected = base64.decode(parts[3]);
  } on FormatException {
    return false;
  }
  if (salt.length < _minSalt || expected.length != _hashLength) return false;
  final actual = pbkdf2Sha256(
    utf8.encode(pin),
    salt,
    iterations,
    expected.length,
  );
  // Constant time: compare every byte.
  var difference = 0;
  for (var i = 0; i < expected.length; i++) {
    difference |= actual[i] ^ expected[i];
  }
  return difference == 0;
}

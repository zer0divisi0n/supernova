import 'dart:convert';
import 'dart:typed_data';

import 'package:supernova_core/supernova_core.dart';
import 'package:test/test.dart';

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

void main() {
  group('SHA-256 manifest', () {
    // FIPS 180-2 test vectors.
    const abc =
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad';
    final manifest = Manifest.decode(
      jsonEncode({
        'schemaVersion': 1,
        'files': [
          {'path': 'cabinets/a.rcfgx', 'size': 3, 'sha256': abc},
        ],
      }),
    );

    test('known checksums', () {
      expect(sha256Hex(_bytes('abc')), abc);
      expect(
        sha256Hex(Uint8List(0)),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
    });

    test('an intact file passes', () {
      expect(
        () => manifest.verify('cabinets/a.rcfgx', _bytes('abc')),
        returnsNormally,
      );
    });

    test('damaged, resized or unlisted files are rejected', () {
      Matcher fails(IntegrityFailure reason) => throwsA(
        isA<IntegrityError>().having((e) => e.reason, 'reason', reason),
      );
      expect(
        () => manifest.verify('cabinets/a.rcfgx', _bytes('abd')),
        fails(IntegrityFailure.wrongChecksum),
      );
      expect(
        () => manifest.verify('cabinets/a.rcfgx', _bytes('abcd')),
        fails(IntegrityFailure.wrongSize),
      );
      expect(
        () => manifest.verify('cabinets/b.rcfgx', _bytes('abc')),
        fails(IntegrityFailure.notListed),
      );
    });

    test('broken manifests are reported', () {
      for (final json in [
        '{',
        '{"schemaVersion": 1}',
        '{"schemaVersion": 1, "files": [{"path": "a", "size": 1, "sha256": "xyz"}]}',
        '{"schemaVersion": 2, "files": []}',
      ]) {
        expect(
          () => Manifest.decode(json),
          throwsFormatException,
          reason: json,
        );
      }
    });
  });

  test('only encrypted Update Sources are accepted', () {
    for (final ok in [
      'https://x.org/lib',
      'ftps://x.org/lib',
      'davs://x.org/lib',
    ]) {
      expect(isEncryptedSource(Uri.parse(ok)), isTrue, reason: ok);
    }
    for (final bad in [
      'http://x.org/lib',
      'ftp://x.org/lib',
      'file:///lib',
      'lib',
    ]) {
      expect(isEncryptedSource(Uri.parse(bad)), isFalse, reason: bad);
    }
  });

  group('PIN hashes', () {
    test('PBKDF2-SHA256 matches RFC 7914', () {
      expect(
        _hex(pbkdf2Sha256(_bytes('password'), _bytes('salt'), 1, 32)),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
      );
      expect(
        _hex(pbkdf2Sha256(_bytes('password'), _bytes('salt'), 2, 32)),
        'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
      );
    });

    test('the right PIN verifies, a wrong one does not', () {
      final stored = hashPin('2468', iterations: 10000);

      expect(verifyPin('2468', stored), isTrue);
      expect(verifyPin('2469', stored), isFalse);
    });

    test('salted, versioned, and the PIN never appears', () {
      final a = hashPin('2468', iterations: 10000);
      final b = hashPin('2468', iterations: 10000);

      expect(a, isNot(b));
      expect(a, startsWith('pbkdf2-sha256\$10000\$'));
      expect(a, isNot(contains('2468')));
    });

    test('unknown formats never verify', () {
      expect(verifyPin('2468', '2468'), isFalse);
      expect(verifyPin('2468', 'md5\$1\$a\$b'), isFalse);
    });
  });

  test(
    'the in-memory secret store keeps, returns and deletes secrets',
    () async {
      final store = MemorySecretStore();

      await store.write('vx.password', 's3cret');
      expect(await store.read('vx.password'), 's3cret');
      await store.delete('vx.password');
      expect(await store.read('vx.password'), isNull);
    },
  );

  group('fail closed', () {
    test('empty, short or truncated hashes never verify', () {
      final salt = base64.encode(List.filled(16, 1));
      for (final stored in [
        'pbkdf2-sha256\$10000\$\$',
        'pbkdf2-sha256\$10000\$$salt\$',
        'pbkdf2-sha256\$10000\$$salt\$${base64.encode([1, 2, 3])}',
        'pbkdf2-sha256\$10000\$${base64.encode([1])}\$${base64.encode(List.filled(32, 0))}',
      ]) {
        expect(verifyPin('2468', stored), isFalse, reason: stored);
      }
    });

    test('absurd iteration counts are refused without work', () {
      final hash = hashPin('2468', iterations: 10000);
      final parts = hash.split(r'$');
      final huge = [parts[0], '2000000000', parts[2], parts[3]].join(r'$');
      final tiny = [parts[0], '1', parts[2], parts[3]].join(r'$');

      expect(verifyPin('2468', huge), isFalse);
      expect(verifyPin('2468', tiny), isFalse);
    });

    test('manifest paths stay inside the library', () {
      String manifest(String path, {int size = 3}) => jsonEncode({
        'schemaVersion': 1,
        'files': [
          {'path': path, 'size': size, 'sha256': 'a' * 64},
        ],
      });
      for (final path in [
        '../x',
        'a/../../x',
        '/etc/x',
        r'C:\x',
        r'a\b',
        'C:x',
        'a//b',
        '',
        'a/\u0000b',
      ]) {
        expect(
          () => Manifest.decode(manifest(path)),
          throwsFormatException,
          reason: path,
        );
      }
      expect(
        () => Manifest.decode(manifest('a', size: -1)),
        throwsFormatException,
      );
    });

    test('duplicate manifest paths are refused, also by case', () {
      final json = jsonEncode({
        'schemaVersion': 1,
        'files': [
          {'path': 'a/B.rcfgx', 'size': 1, 'sha256': 'a' * 64},
          {'path': 'a/b.rcfgx', 'size': 1, 'sha256': 'b' * 64},
        ],
      });
      expect(() => Manifest.decode(json), throwsFormatException);
    });

    test('sources with credentials or without host are refused', () {
      expect(
        isEncryptedSource(Uri.parse('https://user:pw@x.org/lib')),
        isFalse,
      );
      expect(isEncryptedSource(Uri.parse('https:lib')), isFalse);
    });
  });
}

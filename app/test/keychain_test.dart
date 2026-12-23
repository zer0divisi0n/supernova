import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova/keychain.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('the keychain store keeps, returns and deletes secrets', () async {
    final store = KeychainSecretStore(const FlutterSecureStorage());

    await store.write('vx.password', 's3cret');
    expect(await store.read('vx.password'), 's3cret');
    await store.delete('vx.password');
    expect(await store.read('vx.password'), isNull);
  });

  test('keys are namespaced so other apps cannot collide', () async {
    FlutterSecureStorage.setMockInitialValues({'vx.password': 'other'});
    final store = KeychainSecretStore(const FlutterSecureStorage());

    expect(await store.read('vx.password'), isNull);
  });
}

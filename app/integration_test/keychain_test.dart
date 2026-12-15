import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supernova/keychain.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('secrets round-trip through the real keychain', (_) async {
    final store = KeychainSecretStore(const FlutterSecureStorage());
    const key = 'integration-test';
    addTearDown(() => store.delete(key));

    await store.write(key, 's3cret');
    expect(await store.read(key), 's3cret');
    await store.delete(key);
    expect(await store.read(key), isNull);
  });
}

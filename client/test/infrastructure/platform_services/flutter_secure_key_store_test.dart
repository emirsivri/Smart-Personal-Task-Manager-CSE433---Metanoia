import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/platform_services/platform_services.dart';

void main() {
  test('stores, returns and deletes secrets through the plugin', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    const store = FlutterSecureKeyStore();

    expect(await store.get('token'), isNull);

    await store.put('token', 'secret');
    expect(await store.get('token'), 'secret');

    await store.delete('token');
    expect(await store.get('token'), isNull);
  });
}

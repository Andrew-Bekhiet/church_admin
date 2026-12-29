import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/encryption/encryption_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  tearDown(resetGlobalProviderContainer);

  test('a database key that can no longer be read is not replaced with a new '
      'one', () async {
    final storage = _MockSecureStorage();
    when(
      () => storage.containsKey(key: any(named: 'key')),
    ).thenAnswer((_) async => true);
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => null);
    initGlobalProviderContainer([
      secureStorageProvider.overrideWithValue(storage),
    ]);

    await expectLater(
      EncryptionService().getSembastCodec('database'),
      throwsStateError,
    );
    verifyNever(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    );
  });
}

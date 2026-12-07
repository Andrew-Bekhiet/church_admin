import 'package:church_admin/church_admin.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreSessionStorage', () {
    // Where builds before ENG-358's review kept the session.
    const legacyRefreshTokenKey = 'spiritual_core.session.refresh_token';
    const legacyAccessTokenKey = 'spiritual_core.session.access_token';

    test(
      'a session an earlier build kept is deleted from the device',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          legacyRefreshTokenKey: 'refresh-old',
          legacyAccessTokenKey: 'access-old',
        });
        const secureStorage = FlutterSecureStorage();

        await CoreSessionStorage(storage: secureStorage).read();

        expect(await secureStorage.readAll(), isEmpty);
      },
    );
  });
}

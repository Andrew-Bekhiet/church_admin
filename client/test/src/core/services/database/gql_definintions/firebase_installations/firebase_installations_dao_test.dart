import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../fakes/fake_ash_backend.dart';
import '../../../../../fakes/fake_ash_tables_link.dart';

void main() {
  const installationId = 'installation-id';

  late FakeAshBackend backend;

  void serving(FakeAshAction answer) {
    backend = FakeAshBackend(
      [],
      actions: {'registerFirebaseInstallation': answer},
    );
    addTearDown(backend.dispose);
  }

  test('the installation id is sent as the only input', () async {
    Json? sent;
    serving((variables) {
      sent = variables;

      return true;
    });

    await backend.db.firebaseInstallations.registerFirebaseInstallation(
      installationId,
    );

    expect(sent, {
      'input': {'installationId': installationId},
    });
  });

  test('a claim a later session holds is reported as not claimed', () async {
    serving((_) => false);

    expect(
      await backend.db.firebaseInstallations.registerFirebaseInstallation(
        installationId,
      ),
      isFalse,
    );
  });

  test('a server rejection reaches the caller with its code', () async {
    serving(
      (_) => throw const FakeAshRejection('push/invalid-installation-id'),
    );

    await expectLater(
      backend.db.firebaseInstallations.registerFirebaseInstallation(
        installationId,
      ),
      throwsA(
        isA<BackendException>().having(
          (e) => e.code,
          'code',
          'push/invalid-installation-id',
        ),
      ),
    );
  });
}

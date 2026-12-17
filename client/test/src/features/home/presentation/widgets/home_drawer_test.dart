import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/home_core_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  late HomeScreenHarness harness;

  setUp(() => harness = HomeScreenHarness());

  tearDown(defaultTearDown);

  group('manage users entry', () {
    testWidgets('is shown to a user who can manage some users', (
      tester,
    ) async {
      harness.signInAs(
        const User(
          uid: 'manager',
          name: 'manager',
          permissions: PermissionsSet.fromSet({UserPermission.manageAllUsers}),
        ),
      );
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.manageUsers), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('is shown to a user who manages the users of one area', (
      tester,
    ) async {
      harness.signInAs(
        const User(
          uid: 'area-manager',
          name: 'area manager',
          adminOn: [
            AdminOnData(permissionId: 'area-scope', areaAdminOnUsers: true),
          ],
        ),
      );
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.manageUsers), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a user who cannot manage users', (
      tester,
    ) async {
      harness.signInAs(const User(uid: 'servant', name: 'servant'));
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.manageUsers), findsNothing);

      await harness.unmount(tester);
    });
  });

  testWidgets('signing out tells in Arabic digits how many notebook marks '
      'were lost', (tester) async {
    harness
      ..signInAs(const User(uid: 'servant', name: 'servant'))
      ..core.markFailure = const CoreNetworkException(message: 'Offline');
    await harness.pump(tester);
    await harness.core.queueOfflineMarks(2);
    await harness.openDrawer(tester);

    await tester.tap(find.byKey(HomeDrawerKeys.signOut));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(HomeDrawerKeys.lostNotebookMarks)).data,
      contains(2.inArabicDigits),
    );

    await harness.unmount(tester);
  });

  group('«المكتبة» entry', () {
    const libraryProfile = CoreProfile(
      id: 'profile-1',
      displayName: 'مينا',
      role: CoreProfileRole.self,
      features: {CoreFeature.notebook, CoreFeature.library},
      pinProtected: false,
    );

    setUp(() {
      harness
        ..reduceMotion = true
        ..core.profile = libraryProfile;
    });

    testWidgets('is shown to a servant whose profile has the library', (
      tester,
    ) async {
      harness.signInAs(HomeCoreFixture.servant);
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(ServantLibraryDrawerEntryKeys.self), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a user who is no servant, whatever his '
        'profile', (tester) async {
      harness.signInAs(const User(uid: 'uid-reader', name: 'قارئ'));
      await harness.pump(tester);
      await SpiritualNotebookBootstrapCubit.I.load();

      await harness.openDrawer(tester);

      expect(find.byKey(ServantLibraryDrawerEntryKeys.self), findsNothing);

      await harness.unmount(tester);
    });
  });
}

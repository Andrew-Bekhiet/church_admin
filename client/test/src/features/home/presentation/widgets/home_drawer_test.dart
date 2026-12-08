import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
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

  group('«نوتتي» entry', () {
    final servant = User(
      uid: 'servant',
      name: 'servant',
      person: Person(id: 'person-1', name: 'مينا'),
      permissions: const PermissionsSet.fromSet({
        UserPermission.approved,
        UserPermission.readAllData,
      }),
    );
    const notebookProfile = CoreProfile(
      id: 'profile-1',
      displayName: 'مينا',
      role: CoreProfileRole.self,
      features: {CoreFeature.notebook},
      pinProtected: false,
    );

    testWidgets('is hidden until the Core says his notebook is on', (
      tester,
    ) async {
      harness.signInAs(servant);
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.notebook), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets('shows once the Core says his notebook is on', (tester) async {
      harness
        ..signInAs(servant)
        ..notebookBootstrapOnLoad = const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: notebookProfile,
        );
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.notebook), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('opens the notebook', (tester) async {
      harness
        ..signInAs(servant)
        ..notebookBootstrap = const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: notebookProfile,
        );
      await harness.pump(tester);
      await harness.openDrawer(tester);

      await tester.tap(find.byKey(HomeDrawerKeys.notebook));
      await tester.pumpAndSettle();

      expect(harness.currentLocation, ServantNotebookRoute.routePath);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a profile without the notebook', (
      tester,
    ) async {
      harness
        ..signInAs(servant)
        ..notebookBootstrap = const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: CoreProfile(
            id: 'profile-1',
            displayName: 'مينا',
            role: CoreProfileRole.self,
            features: {CoreFeature.library},
            pinProtected: false,
          ),
        );
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.notebook), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a servant the Core has no notebook for', (
      tester,
    ) async {
      harness
        ..signInAs(servant)
        ..notebookBootstrap = const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
        );
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.notebook), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a user the Core knows nothing of', (
      tester,
    ) async {
      harness
        ..signInAs(const User(uid: 'user', name: 'user'))
        ..notebookBootstrap = const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: notebookProfile,
        );
      await harness.pump(tester);

      await harness.openDrawer(tester);

      expect(find.byKey(HomeDrawerKeys.notebook), findsNothing);

      await harness.unmount(tester);
    });
  });

  testWidgets('signing out tells in Arabic digits how many notebook marks '
      'were lost', (tester) async {
    harness
      ..signInAs(const User(uid: 'servant', name: 'servant'))
      ..lostNotebookMarks = 2;
    await harness.pump(tester);
    await harness.openDrawer(tester);

    await tester.tap(find.byKey(HomeDrawerKeys.signOut));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(HomeDrawerKeys.lostNotebookMarks)).data,
      contains(harness.lostNotebookMarks.inArabicDigits),
    );

    await harness.unmount(tester);
  });
}

import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_drawer.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_my_class_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/follow_servants_drawer_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_drawer_entry.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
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
      await harness.container
          .read(spiritualNotebookBootstrapCubitProvider)
          .load();

      await harness.openDrawer(tester);

      expect(find.byKey(ServantLibraryDrawerEntryKeys.self), findsNothing);

      await harness.unmount(tester);
    });
  });

  group('«متابعة الخدام» entry', () {
    const secondClass = CoreCohort(
      id: 'cohort-2',
      ref: 'grp:class-2',
      name: 'تانية ثانوي بنات',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );

    const libraryProfile = CoreProfile(
      id: 'profile-1',
      displayName: 'مينا',
      role: CoreProfileRole.self,
      features: {CoreFeature.notebook, CoreFeature.library},
      pinProtected: false,
    );

    Future<void> openOnSecondClass(
      WidgetTester tester, {
      CoreProfile profile = HomeCoreFixture.notebookProfile,
    }) async {
      harness
        ..reduceMotion = true
        ..featureFlags = FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        )
        ..core.profile = profile
        ..core.cohorts = const [
          HomeCoreFixture.myClass,
          secondClass,
          HomeCoreFixture.servantsCohort,
        ]
        ..signInAs(HomeCoreFixture.priest);
      await harness.pump(tester);
      harness.container
          .read(spiritualNotebookBootstrapCubitProvider)
          .selectCohort(secondClass);
      await tester.pumpAndSettle();
      await harness.openDrawer(tester);
    }

    testWidgets('opens the class page on the servants cohort, once, however '
        'fast it is tapped', (tester) async {
      await openOnSecondClass(tester);

      await tester.tap(find.byKey(FollowServantsDrawerEntryKeys.self));
      await tester.tap(
        find.byKey(FollowServantsDrawerEntryKeys.self),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(harness.router.router.stack, const [
        HomeScreenRoute(),
        ServantClassRoute(),
      ]);
      expect(
        harness.container
            .read(spiritualNotebookBootstrapCubitProvider)
            .state
            .selectedCohort,
        HomeCoreFixture.servantsCohort,
      );
      expect(
        [
          for (final event
              in harness.analytics.trackedEventsOf<DrawerDestinationOpen>())
            event.properties,
        ],
        [
          {'destination': 'followServants'},
        ],
      );

      await harness.unmount(tester);
    });

    testWidgets('«المكتبة» opens once however fast it is tapped', (
      tester,
    ) async {
      await openOnSecondClass(tester, profile: libraryProfile);

      await tester.tap(find.byKey(ServantLibraryDrawerEntryKeys.self));
      await tester.tap(
        find.byKey(ServantLibraryDrawerEntryKeys.self),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(harness.router.router.stack, const [
        HomeScreenRoute(),
        ServantLibraryRoute(),
      ]);

      await harness.unmount(tester);
    });

    testWidgets("leaves the home's class card on the class it showed", (
      tester,
    ) async {
      await openOnSecondClass(tester);
      await tester.tap(find.byKey(FollowServantsDrawerEntryKeys.self));
      await tester.pumpAndSettle();

      await harness.router.router.pop();
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(HomeMyClassCardKeys.className)).data,
        secondClass.name,
      );

      await harness.unmount(tester);
    });

    testWidgets('leaves the drawer whole on a small phone with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openOnSecondClass(tester, profile: libraryProfile);

      tester.view.physicalSize = const Size(300, 568);
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLibraryDrawerEntryKeys.self), findsOneWidget);
      expect(find.byKey(FollowServantsDrawerEntryKeys.self), findsOneWidget);
      expect(tester.takeException(), isNull);

      await harness.unmount(tester);
    });

    testWidgets('on a phone held sideways, signing out stays on screen and '
        'the rows scroll', (tester) async {
      await openOnSecondClass(tester, profile: libraryProfile);

      tester.view
        ..physicalSize = const Size(844, 369)
        ..devicePixelRatio = 1;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(HomeDrawerKeys.signOut)).bottom,
        lessThanOrEqualTo(369),
      );
      for (final row in [
        find.byKey(ServantLibraryDrawerEntryKeys.self),
        find.byKey(FollowServantsDrawerEntryKeys.self),
        find.byKey(HomeDrawerKeys.advancedSearch),
      ]) {
        await tester.scrollUntilVisible(
          row,
          50,
          scrollable: find.descendant(
            of: find.byType(NavigationDrawer),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        expect(row.hitTestable(), findsOneWidget);
      }

      await harness.unmount(tester);
    });
  });
}

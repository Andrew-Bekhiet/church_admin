import 'dart:async';

import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_birthdays_section.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_rows.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_cards.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_my_class_card.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_notebook_today_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/streak_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_bell.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/fake_home_daily_data_repository.dart';
import '../../support/home_core_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  late HomeScreenHarness harness;

  setUp(() {
    harness = HomeScreenHarness()
      ..reduceMotion = true
      ..signInAs(HomeCoreFixture.servant);
  });

  tearDown(defaultTearDown);

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data ?? '';

  group('«نوتتي النهارده»', () {
    testWidgets('shows a servant with the notebook his tree, streak and '
        "today's water", (tester) async {
      harness.core.profile = HomeCoreFixture.notebookProfile;
      await harness.pump(tester);

      final today = harness.core.today;
      expect(
        textOf(tester, HomeNotebookTodayCardKeys.streak),
        today.progress.streak.streakInWords,
      );
      final water = tester.widget<ServantWaterToday>(
        find.byKey(HomeNotebookTodayCardKeys.water),
      );
      expect(
        water.drops.map((drop) => drop.done),
        today.waterItems.map((item) => item.isCompleted),
      );

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a profile without the notebook', (
      tester,
    ) async {
      harness.core.profile = const CoreProfile(
        id: 'profile-1',
        displayName: 'مينا',
        role: CoreProfileRole.self,
        features: {CoreFeature.library},
        pinProtected: false,
      );
      await harness.pump(tester);

      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a servant the Core has no notebook for', (
      tester,
    ) async {
      await harness.pump(tester);

      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a user the Core has not synced', (
      tester,
    ) async {
      harness.core.sessionFailure = const CoreUserNotProvisionedException(
        message: 'Not synced',
      );
      await harness.pump(tester);

      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);
      expect(find.byKey(CoreSessionGateKeys.notProvisioned), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets('goes once the Core turns his notebook off', (tester) async {
      harness.core.profile = HomeCoreFixture.notebookProfile;
      await harness.pump(tester);
      harness.core.profile = const CoreProfile(
        id: 'profile-1',
        displayName: 'مينا',
        role: CoreProfileRole.self,
        features: {},
        pinProtected: false,
      );

      harness.core.refuseARequest();
      await tester.pumpAndSettle();

      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);

      await harness.unmount(tester);
    });

    for (final isBeta in [true, false]) {
      testWidgets('shows «بيتا» only while spiritual_notebook_beta is on '
          '($isBeta)', (tester) async {
        harness
          ..core.profile = HomeCoreFixture.notebookProfile
          ..featureFlags = FakeFeatureFlagsRepo(
            isSpiritualNotebookBeta: isBeta,
          );
        await harness.pump(tester);

        expect(
          find.byKey(HomeNotebookTodayCardKeys.tag),
          isBeta ? findsOneWidget : findsNothing,
        );

        await harness.unmount(tester);
      });
    }

    testWidgets('«افتح نوتتي» opens the notebook', (tester) async {
      harness.core.profile = HomeCoreFixture.notebookProfile;
      await harness.pump(tester);

      await harness.openSummarySection(
        tester,
        HomeNotebookTodayCardKeys.openButton,
      );

      expect(harness.currentLocation, ServantNotebookRoute.routePath);

      await harness.unmount(tester);
    });

    testWidgets("coming back from the notebook shows today's water as the "
        'servant left it', (tester) async {
      harness.core.profile = HomeCoreFixture.notebookProfile;
      await harness.pump(tester);
      await harness.openSummarySection(
        tester,
        HomeNotebookTodayCardKeys.openButton,
      );
      harness.core.today = HomeCoreFixture.dayWith(sleepDone: true);

      unawaited(harness.router.router.pop());
      await tester.pumpAndSettle();

      final water = tester.widget<ServantWaterToday>(
        find.byKey(HomeNotebookTodayCardKeys.water),
      );
      expect(water.drops.every((drop) => drop.done), isTrue);

      await harness.unmount(tester);
    });
  });

  group('«فصلي»', () {
    testWidgets('shows a servant with a class his class, coming soon, while '
        'follow-up is off', (tester) async {
      harness.core.cohorts = const [HomeCoreFixture.myClass];
      await harness.pump(tester);

      expect(
        textOf(tester, HomeMyClassCardKeys.className),
        HomeCoreFixture.myClass.name,
      );
      final tagLabel = find.descendant(
        of: find.byKey(HomeMyClassCardKeys.tag),
        matching: find.byKey(SpiritualNotebookTagKeys.label),
      );
      expect(tester.widget<Text>(tagLabel).data, 'قريبا');

      await harness.unmount(tester);
    });

    testWidgets('opens nothing while follow-up is off', (tester) async {
      harness.core.cohorts = const [HomeCoreFixture.myClass];
      await harness.pump(tester);

      await harness.openSummarySection(tester, HomeMyClassCardKeys.className);

      expect(harness.currentLocation, HomeScreenRoute.routePath);

      await harness.unmount(tester);
    });

    group('while follow-up is on', () {
      setUp(() {
        harness
          ..featureFlags = FakeFeatureFlagsRepo(
            enableSpiritualNotebookSupervision: true,
          )
          ..core.cohorts = const [HomeCoreFixture.myClass];
      });

      testWidgets('counts his members, who completed today and the thirsty '
          'trees', (tester) async {
        await harness.pump(tester);

        final summary = harness.core.classSummary;
        expect(
          [
            HomeMyClassCardKeys.membersValue,
            HomeMyClassCardKeys.completeTodayValue,
            HomeMyClassCardKeys.thirstyValue,
          ].map((key) => textOf(tester, key)),
          [
            summary.items.length,
            summary.completedTodayCount,
            summary.thirstyCount,
          ].map((count) => count.inArabicDigits),
        );

        await harness.unmount(tester);
      });

      testWidgets('opens «فصلي»', (tester) async {
        await harness.pump(tester);

        await harness.openSummarySection(
          tester,
          HomeMyClassCardKeys.className,
        );

        expect(harness.currentLocation, ServantClassRoute.routePath);

        await harness.unmount(tester);
      });

      testWidgets('opens «فصلي» while its figures still load', (tester) async {
        harness.core.classSummaryNeverAnswers = true;
        await harness.pump(tester);

        await harness.openSummarySection(
          tester,
          HomeMyClassCardKeys.className,
        );

        expect(harness.currentLocation, ServantClassRoute.routePath);

        await harness.unmount(tester);
      });

      testWidgets('opens «فصلي» when its figures fail to load', (tester) async {
        harness.core.classSummaryFailure = const CoreNetworkException(
          message: 'Offline',
        );
        await harness.pump(tester);

        await harness.openSummarySection(
          tester,
          HomeMyClassCardKeys.className,
        );

        expect(harness.currentLocation, ServantClassRoute.routePath);

        await harness.unmount(tester);
      });

      testWidgets('shows his class without the figures it could not load', (
        tester,
      ) async {
        harness.core.classSummaryFailure = const CoreNetworkException(
          message: 'Offline',
        );
        await harness.pump(tester);

        expect(find.byKey(HomeMyClassCardKeys.self), findsOneWidget);
        expect(find.byKey(HomeMyClassCardKeys.members), findsNothing);

        await harness.unmount(tester);
      });
    });

    testWidgets('is hidden from a servant who only follows servants', (
      tester,
    ) async {
      harness.core.cohorts = const [HomeCoreFixture.servantsCohort];
      await harness.pump(tester);

      expect(find.byKey(HomeMyClassCardKeys.self), findsNothing);

      await harness.unmount(tester);
    });
  });

  testWidgets('a user who is no servant never reaches the Core from the home', (
    tester,
  ) async {
    harness
      ..signInAs(const User(uid: 'uid-reader', name: 'قارئ'))
      ..core.profile = HomeCoreFixture.notebookProfile
      ..core.cohorts = const [HomeCoreFixture.myClass];
    await harness.pump(tester);

    expect(find.byType(CoreSessionGate), findsNothing);

    await harness.unmount(tester);
  });

  group('the requests bell', () {
    setUp(() => harness.core.cohorts = const [HomeCoreFixture.myClass]);

    testWidgets('shows a servant with a class to review', (tester) async {
      await harness.pump(tester);

      expect(find.byKey(ServantRequestsBellKeys.self), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('is hidden from a user who is no servant', (tester) async {
      harness.signInAs(const User(uid: 'uid-reader', name: 'قارئ'));
      await harness.pump(tester);

      expect(find.byKey(ServantRequestsBellKeys.self), findsNothing);

      await harness.unmount(tester);
    });
  });

  group('a Core that fails', () {
    void expectTheRestOfTheHome() {
      for (final key in [
        HomeModeCardsKeys.modeKeyFor(HomeMode.sundaySchool),
        HomeBirthdaysSectionKeys.birthdaysButtonKey,
        HomeDailyTextRowsKeys.self,
      ]) {
        expect(find.byKey(key), findsOneWidget);
      }
      for (final key in [
        HomeNotebookTodayCardKeys.self,
        HomeMyClassCardKeys.self,
        CoreSessionGateKeys.loading,
        CoreSessionGateKeys.unavailable,
        CoreStatusViewKeys.action,
      ]) {
        expect(find.byKey(key), findsNothing);
      }
    }

    setUp(() {
      harness
        ..dailyData = FakeHomeDailyDataRepository(birthdays: ['ann'])
        ..core.profile = HomeCoreFixture.notebookProfile
        ..core.cohorts = const [HomeCoreFixture.myClass];
    });

    testWidgets('out of reach, leaves the rest of the home as it is, with no '
        'error', (tester) async {
      harness.core.sessionFailure = const CoreNetworkException(
        message: 'Offline',
      );
      await harness.pump(tester);

      expectTheRestOfTheHome();

      await harness.unmount(tester);
    });

    testWidgets('that never answers does not hold the home back', (
      tester,
    ) async {
      harness.core.neverAnswers = true;
      await harness.pump(tester);

      expectTheRestOfTheHome();

      await harness.unmount(tester);
    });

    testWidgets("failing to load the servant's profile shows no error", (
      tester,
    ) async {
      harness.core.profileFailure = const CoreNetworkException(
        message: 'Offline',
      );
      await harness.pump(tester);

      expectTheRestOfTheHome();

      await harness.unmount(tester);
    });
  });
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

void main() {
  const profile = ServantNotebookCubitFixture.profile;
  late MockCoreNotebookApi notebookApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  Future<void> pumpScreenWhile(
    WidgetTester tester,
    SpiritualNotebookBootstrapState state,
  ) {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: state,
    );

    return SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider<SpiritualNotebookBootstrapCubit>.value(
        value: bootstrap,
        child: const ServantAccountScreen(),
      ),
    );
  }

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  /// The account of a servant one follower sees, as the app's flag and his
  /// profile have questions.
  Future<void> pumpAccountWith(
    WidgetTester tester, {
    required bool flagOn,
    required bool hasFeature,
  }) async {
    final asking = CoreProfile(
      id: profile.id,
      displayName: profile.displayName,
      role: profile.role,
      features: {if (hasFeature) CoreFeature.ruleQuestions},
      pinProtected: false,
    );
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookRuleQuestions: flagOn),
      ),
    ]);
    when(() => notebookApi.getFollowers(profile.id)).thenAnswer(
      (_) async => const [
        FollowerView(
          name: 'أبونا بيشوي',
          role: FollowerRole.servant,
          permissions: [CoreServantPermission.view],
        ),
      ],
    );
    when(() => notebookApi.getInbox(profile.id)).thenAnswer(
      (_) async => const InboxPage(items: [], unreadCount: 0),
    );
    when(
      () => notebookApi.getNotificationPrefs(profile.id),
    ).thenAnswer((_) async => const []);
    when(
      () => notebookApi.getItemReminders(profile.id),
    ).thenAnswer((_) async => const []);

    await pumpScreenWhile(
      tester,
      SpiritualNotebookBootstrapLoaded(cohorts: const [], profile: asking),
    );
    await tester.pumpAndSettle();
  }

  group('ServantAccountScreen', () {
    for (final (name, flagOn, hasFeature, said) in [
      ('names who reads the shared answers', true, true, 1),
      ('names no reader while the app has questions off', false, true, 0),
      ('names no reader while the profile has questions off', true, false, 0),
    ]) {
      testWidgets(name, (tester) async {
        await pumpAccountWith(tester, flagOn: flagOn, hasFeature: hasFeature);

        expect(
          find.byKey(ServantFollowersCardKeys.readsAnswersFor(0)),
          findsNWidgets(said),
        );
      });
    }

    testWidgets('«حسابي» holds its place while the account is read', (
      tester,
    ) async {
      await pumpScreenWhile(tester, const SpiritualNotebookBootstrapLoading());

      expect(
        find.descendant(
          of: find.byKey(ServantAccountScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('«حسابي» holds its place while what it lists is read', (
      tester,
    ) async {
      when(
        () => notebookApi.getFollowers(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getInbox(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getNotificationPrefs(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getItemReminders(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);

      await pumpScreenWhile(
        tester,
        const SpiritualNotebookBootstrapLoaded(cohorts: [], profile: profile),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantAccountScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });
  });
}

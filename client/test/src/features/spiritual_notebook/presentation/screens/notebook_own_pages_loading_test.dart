import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';
import '../../support/servant_requests_fixtures.dart'
    show MockCoreSupervisionApi;

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  const profile = ServantNotebookCubitFixture.profile;
  late MockCoreNotebookApi notebookApi;
  late MockCoreSupervisionApi supervisionApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  void bootstrapIs(SpiritualNotebookBootstrapState state) => whenListen(
    bootstrap,
    const Stream<SpiritualNotebookBootstrapState>.empty(),
    initialState: state,
  );

  ({NotebookSkeletonShape shape, bool isPage}) layoutAt(
    WidgetTester tester,
    Key key,
  ) {
    final skeleton = tester.widget<NotebookSkeleton>(find.byKey(key));

    return (shape: skeleton.shape, isPage: skeleton.isPage);
  }

  Future<void> pump(WidgetTester tester, Widget page) =>
      SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider<SpiritualNotebookBootstrapCubit>.value(
          value: bootstrap,
          child: page,
        ),
        disableAnimations: true,
      );

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    supervisionApi = MockCoreSupervisionApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    bootstrapIs(
      const SpiritualNotebookBootstrapLoaded(
        cohorts: [],
        profile: profile,
      ),
    );
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      const User(
        uid: 'servant-id',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({UserPermission.approved}),
      ),
    );
    final connectivity = MockConnectivityService();
    when(
      () => connectivity.connectivityStream,
    ).thenAnswer((_) => BehaviorSubject.seeded(true).stream);
    SharedPreferences.setMockInitialValues({});
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      connectivityServiceProvider.overrideWithValue(connectivity),
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      coreSupervisionApiProvider.overrideWithValue(supervisionApi),
      offlineMarkQueueProvider.overrideWithValue(OfflineMarkQueue()),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      ),
    ]);
  });

  tearDown(defaultTearDown);

  group('A page of his own that loads holds its place with its blocks:', () {
    testWidgets('«نوتتي» while the account is read', (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());

      await pump(tester, const ServantNotebookScreen());

      expect(layoutAt(tester, ServantNotebookScreenKeys.loading), (
        shape: NotebookSkeletonShape.notebook,
        isPage: true,
      ));
    });

    testWidgets('«نوتتي» while the day is read', (tester) async {
      when(
        () => notebookApi.getDay(any(), any()),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getDayRange(
          any(),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(tester, const ServantNotebookScreen());
      await tester.pump();

      expect(layoutAt(tester, ServantNotebookScreenKeys.loading), (
        shape: NotebookSkeletonShape.notebook,
        isPage: true,
      ));
    });

    testWidgets('his own rule', (tester) async {
      when(
        () => notebookApi.getRule(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(
        tester,
        ServantOwnRuleScreen(
          profileId: profile.id,
          displayName: profile.displayName,
        ),
      );

      expect(layoutAt(tester, ServantOwnRuleScreenKeys.loading), (
        shape: NotebookSkeletonShape.rule,
        isPage: true,
      ));
    });

    testWidgets('«حسابي» while the account is read', (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());

      await pump(tester, const ServantAccountScreen());

      expect(layoutAt(tester, ServantAccountScreenKeys.loading), (
        shape: NotebookSkeletonShape.cards,
        isPage: true,
      ));
    });

    testWidgets('«حسابي» while what it lists is read', (tester) async {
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

      await pump(tester, const ServantAccountScreen());

      expect(layoutAt(tester, ServantAccountScreenKeys.loading), (
        shape: NotebookSkeletonShape.cards,
        isPage: true,
      ));
    });

    testWidgets('the library', (tester) async {
      when(
        () => supervisionApi.getLibraryBooks(),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(tester, const ServantLibraryScreen());

      expect(layoutAt(tester, ServantLibraryScreenKeys.loading), (
        shape: NotebookSkeletonShape.grid,
        isPage: true,
      ));
    });

    testWidgets('his medals', (tester) async {
      when(
        () => notebookApi.getMedals(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(tester, ServantOwnMedalsScreen(profileId: profile.id));

      expect(layoutAt(tester, ServantOwnMedalsScreenKeys.loading), (
        shape: NotebookSkeletonShape.grid,
        isPage: true,
      ));
    });
  });
}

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
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreNotebookApi notebookApi;
  late MockCoreSupervisionApi supervisionApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;
  late StreamController<SpiritualNotebookBootstrapState> bootstrapStates;

  void bootstrapIs(SpiritualNotebookBootstrapState state) => whenListen(
    bootstrap,
    bootstrapStates.stream,
    initialState: state,
  );

  Finder skeletonAt(Key key) => find.descendant(
    of: find.byKey(key),
    matching: find.byKey(NotebookSkeletonKeys.pulse),
  );

  Future<void> pump(WidgetTester tester, Widget page) =>
      SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider<SpiritualNotebookBootstrapCubit>.value(
          value: bootstrap,
          child: page,
        ),
        disableAnimations: true,
      );

  Future<void> failTheCall(
    WidgetTester tester,
    Completer<Never> answer,
  ) async {
    answer.completeError(offline);
    await tester.pumpAndSettle();
  }

  Future<void> failTheClasses(WidgetTester tester) async {
    bootstrapStates.add(const SpiritualNotebookBootstrapFailed(error: offline));
    await tester.pumpAndSettle();
  }

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    supervisionApi = MockCoreSupervisionApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    bootstrapStates = StreamController.broadcast();
    bootstrapIs(
      const SpiritualNotebookBootstrapLoaded(cohorts: [], profile: profile),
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

  tearDown(() async {
    await bootstrapStates.close();
    defaultTearDown();
  });

  group('A page of his own that loads holds its place with blocks until it '
      'fails or arrives:', () {
    testWidgets('«نوتتي» while the account is read', (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());
      await pump(tester, const ServantNotebookScreen());
      expect(skeletonAt(ServantNotebookScreenKeys.loading), findsOneWidget);

      await failTheClasses(tester);

      expect(find.byKey(ServantNotebookScreenKeys.loading), findsNothing);
    });

    testWidgets('«نوتتي» while the day is read', (tester) async {
      final answer = Completer<Never>();
      when(
        () => notebookApi.getDay(any(), any()),
      ).thenAnswer((_) => answer.future);
      when(
        () => notebookApi.getDayRange(
          any(),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) => answer.future);
      await pump(tester, const ServantNotebookScreen());
      await tester.pump();
      expect(skeletonAt(ServantNotebookScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(ServantNotebookScreenKeys.loading), findsNothing);
    });

    testWidgets('his own rule', (tester) async {
      final answer = Completer<Never>();
      when(
        () => notebookApi.getRule(profile.id),
      ).thenAnswer((_) => answer.future);
      await pump(
        tester,
        ServantOwnRuleScreen(
          profileId: profile.id,
          displayName: profile.displayName,
        ),
      );
      expect(skeletonAt(ServantOwnRuleScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(ServantOwnRuleScreenKeys.loading), findsNothing);
    });

    testWidgets('«حسابي» while the account is read', (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());
      await pump(tester, const ServantAccountScreen());
      expect(skeletonAt(ServantAccountScreenKeys.loading), findsOneWidget);

      await failTheClasses(tester);

      expect(find.byKey(ServantAccountScreenKeys.loading), findsNothing);
    });

    testWidgets('«حسابي» while what it lists is read', (tester) async {
      final answer = Completer<Never>();
      when(
        () => notebookApi.getFollowers(profile.id),
      ).thenAnswer((_) => answer.future);
      when(
        () => notebookApi.getInbox(profile.id),
      ).thenAnswer((_) => answer.future);
      when(
        () => notebookApi.getNotificationPrefs(profile.id),
      ).thenAnswer((_) => answer.future);
      when(
        () => notebookApi.getItemReminders(profile.id),
      ).thenAnswer((_) => answer.future);
      await pump(tester, const ServantAccountScreen());
      expect(skeletonAt(ServantAccountScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(ServantAccountScreenKeys.loading), findsNothing);
    });

    testWidgets('the library', (tester) async {
      final books = Completer<List<LibraryBook>>();
      when(
        () => supervisionApi.getLibraryBooks(),
      ).thenAnswer((_) => books.future);
      await pump(tester, const ServantLibraryScreen());
      expect(skeletonAt(ServantLibraryScreenKeys.loading), findsOneWidget);

      books.complete(const []);
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLibraryScreenKeys.loading), findsNothing);
    });

    testWidgets('his medals', (tester) async {
      final answer = Completer<Never>();
      when(
        () => notebookApi.getMedals(profile.id),
      ).thenAnswer((_) => answer.future);
      await pump(tester, ServantOwnMedalsScreen(profileId: profile.id));
      expect(skeletonAt(ServantOwnMedalsScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(ServantOwnMedalsScreenKeys.loading), findsNothing);
    });
  });
}

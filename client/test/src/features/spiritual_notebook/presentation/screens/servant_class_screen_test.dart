import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

class MockPersonsDAO extends Mock implements PersonsDAO {}

class MockCoreSessionCubit extends MockCubit<CoreSessionState>
    implements CoreSessionCubit {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const summaryPath = '/v1/cohorts/cohort-1/summary';
  const memberRef = 'person-1';

  late FakeCoreServer server;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(Person(id: '', name: ''));
  });

  setUp(() {
    server = FakeCoreServer()
      ..reply(summaryPath, [
        const FakeCoreReply(200, {
          'cohort_id': 'cohort-1',
          'day': '2026-12-01',
          'items': [
            {
              'person_ref': memberRef,
              'linked': true,
              'days_7d': [true, true, false, true, true, false, true],
              'tree': {
                'stage': 2,
                'shape': 'seed',
                'thirst_level': 2,
                'thirsty_since': '2026-11-29T22:00:00.000Z',
              },
              'tree_thirst_state': 'thirsty',
            },
          ],
        }),
      ])
      ..reply('/v1/cohorts/cohort-1/link-requests', [
        const FakeCoreReply(200, {'items': []}),
      ]);
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
        pendingRequestsCount: 2,
      ),
    );
  });
  tearDown(defaultTearDown);

  testWidgets('«فصلي» holds its place while the classes are read', (
    tester,
  ) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoading(),
    );
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());

    expect(find.byKey(ServantClassScreenKeys.loading), findsOneWidget);
  });

  testWidgets('while follow-up is on, «فصلي» opens on «المتابعة» with each '
      "member's tree and last seven days", (tester) async {
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(
      find.byKey(ServantMemberTileKeys.treeFor(memberRef)),
      findsOneWidget,
    );
    expect(
      find.byKey(ServantMemberTileKeys.lastDaysFor(memberRef)),
      findsOneWidget,
    );
  });

  testWidgets("while follow-up is on, the header counts the class's members", (
    tester,
  ) async {
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(ServantCohortHeaderKeys.kindLine)).data,
      '${classCohort.kind.label}، ${1.inArabicDigits} مخدوم',
    );
  });

  testWidgets('while follow-up is off, «فصلي» opens on «المخدومين» and '
      'nothing reaches the Core', (tester) async {
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: false,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantCohortPeopleViewKeys.people), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('while follow-up is off, «المتابعة» is tagged «قريبا» and does '
      'not open', (tester) async {
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: false,
    );
    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ServantClassScreenKeys.followUpTab));
    await tester.pumpAndSettle();

    final tag = find.descendant(
      of: find.byKey(ServantClassScreenKeys.followUpTab),
      matching: find.byKey(SpiritualNotebookTagKeys.label),
    );
    expect(tester.widget<Text>(tag).data, 'قريبا');
    expect(find.byKey(ServantCohortPeopleViewKeys.people), findsOneWidget);
  });

  for (final followUpOn in [true, false]) {
    testWidgets('the requests tab counts what the bell counts, follow-up '
        '${followUpOn ? 'on' : 'off'}', (tester) async {
      server.reply('/v1/cohorts/cohort-1/link-requests', [
        const FakeCoreReply(200, {
          'items': [
            {'id': 'link-1', 'state': 'pending', 'tier': 'high'},
          ],
        }),
      ]);
      _ClassScreenFixtures.overrideProviders(
        server: server,
        bootstrap: bootstrap,
        followUpOn: followUpOn,
      );

      await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.byKey(ServantClassScreenKeys.requestsLabel))
            .data,
        'الطلبات (${bootstrap.state.pendingRequestsCount.inArabicDigits})',
      );
    });
  }

  testWidgets('at phone width «الطلبات» shows its count whole in its tab', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    final labelFinder = find.byKey(ServantClassScreenKeys.requestsLabel);
    final label = tester.renderObject<RenderParagraph>(
      find.descendant(of: labelFinder, matching: find.byType(RichText)),
    );
    final shown = tester.getRect(labelFinder);
    expect(
      label.size.width,
      greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity)),
    );
    expect(
      tester
          .getRect(find.byKey(ServantClassScreenKeys.requestsTab))
          .intersect(shown),
      shown,
    );
  });

  testWidgets('with no request waiting, «الطلبات» shows no count', (
    tester,
  ) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
      ),
    );
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(ServantClassScreenKeys.requestsLabel))
          .data,
      'الطلبات',
    );
  });

  testWidgets("while group rules are on, the header offers the class's rules", (
    tester,
  ) async {
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
      groupRulesOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantCohortHeaderKeys.rulesButton), findsOneWidget);
  });

  testWidgets('while group rules are off, the header has no rules button', (
    tester,
  ) async {
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantCohortHeaderKeys.rulesButton), findsNothing);
  });

  testWidgets('classes that fail to load offer to retry, not «no classes»', (
    tester,
  ) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapFailed(
        error: CoreNetworkException(message: 'Offline'),
      ),
    );
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantClassScreenKeys.loadFailed), findsOneWidget);
    expect(find.byKey(ServantClassScreenKeys.emptyState), findsNothing);
  });

  testWidgets('a class whose points board is off loses its board card', (
    tester,
  ) async {
    server.reply('/v1/leaderboard', [
      FakeCoreReply.error(403, 'feature_disabled'),
    ]);
    _ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );
    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(ServantCohortContentKeys.leaderboardCard),
    );
    await tester.tap(find.byKey(ServantCohortContentKeys.leaderboardCard));
    await tester.pumpAndSettle();

    expect(
      find.byKey(ServantCohortContentKeys.statCompletedToday),
      findsOneWidget,
    );
    expect(
      find.byKey(ServantCohortContentKeys.leaderboardCard),
      findsNothing,
    );
  });
}

abstract final class _ClassScreenFixtures {
  static void overrideProviders({
    required FakeCoreServer server,
    required SpiritualNotebookBootstrapCubit bootstrap,
    required bool followUpOn,
    bool groupRulesOn = false,
  }) {
    final resolver = MockPersonDirectoryResolver();
    when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
    final persons = MockPersonsDAO();
    when(
      () => persons.streamAll(
        where: any(named: 'where'),
        orderBy: any(named: 'orderBy'),
      ),
    ).thenAnswer(
      (_) => PaginatableStream<Person, Object?>.simple(
        factory: (_) => Stream.value(
          const PaginatableStreamResponse<Person>(data: []),
        ),
      ),
    );
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(persons);
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);
    final session = MockCoreSessionCubit();
    when(session.ensureSession).thenAnswer((_) async {});
    whenListen(
      session,
      const Stream<CoreSessionState>.empty(),
      initialState: CoreSessionReady(
        tokens: CoreSessionTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
          expiresAt: DateTime.utc(2026, 12, 7, 12),
          accountId: 'account-1',
          firebaseUid: 'uid-servant-a',
        ),
      ),
    );
    initGlobalProviderContainer([
      coreSupervisionApiProvider.overrideWithValue(
        CoreSupervisionApi(
          http: CoreHttpClient(
            dio: Dio()..httpClientAdapter = server,
            config: CoreApiConfig(
              baseUri: Uri.parse('https://core.example.test'),
            ),
          ),
        ),
      ),
      personDirectoryResolverProvider.overrideWithValue(resolver),
      coreSessionCubitProvider.overrideWithValue(session),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: followUpOn,
          enableSpiritualNotebookGroupRules: groupRulesOn,
        ),
      ),
      databaseServiceProvider.overrideWithValue(database),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]);
  }
}

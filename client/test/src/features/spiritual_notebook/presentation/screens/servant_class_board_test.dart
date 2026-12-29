import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_leaderboard_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_filters.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/class_screen_fixtures.dart';
import '../../support/fake_core_server.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    studyYear: 4,
  );

  late FakeCoreServer server;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(Person(id: '', name: ''));
  });

  setUp(() {
    server = FakeCoreServer()
      ..reply('/v1/cohorts/cohort-1/summary', [
        const FakeCoreReply(200, {
          'cohort_id': 'cohort-1',
          'day': '2026-12-01',
          'items': <Object>[],
        }),
      ])
      ..reply('/v1/cohorts/cohort-1/link-requests', [
        const FakeCoreReply(200, {'items': <Object>[]}),
      ])
      ..reply('/v1/cohorts/cohort-1/edit-requests', [
        const FakeCoreReply(200, {'items': <Object>[]}),
      ]);
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    when(() => bootstrap.requestCohorts).thenReturn(const [classCohort]);
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
      ),
    );
  });
  tearDown(defaultTearDown);

  group('the points board of the class', () {
    const under = ServantMemberMedalsRoute(
      title: 'أوسمتي',
      medals: MedalCollection(earned: [], locked: []),
    );
    const boardOn = FakeCoreReply(200, {
      'period': 'year',
      'study_years': [4],
      'items': <Object>[],
    });

    Future<KaiselRouter<AppRoute>> pumpClass(WidgetTester tester) async {
      ClassScreenFixtures.overrideProviders(
        server: server,
        bootstrap: bootstrap,
        followUpOn: true,
      );
      final router = await SpiritualNotebookTestApp.pumpRoute(tester, under);
      unawaited(router.push(const ServantClassRoute()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(ServantCohortContentKeys.leaderboardCard),
      );
      await tester.pumpAndSettle();

      return router;
    }

    testWidgets('a class whose points board is off loses its board card', (
      tester,
    ) async {
      server.reply('/v1/leaderboard', [
        FakeCoreReply.error(403, 'feature_disabled'),
      ]);
      final router = await pumpClass(tester);

      await tester.tap(find.byKey(ServantCohortContentKeys.leaderboardCard));
      await tester.pumpAndSettle();

      expect(router.stack, const [under, ServantClassRoute()]);
      expect(
        find.byKey(ServantCohortContentKeys.statCompletedToday),
        findsOneWidget,
      );
      expect(
        find.byKey(ServantCohortContentKeys.leaderboardCard),
        findsNothing,
      );
    });

    testWidgets('a board gone back from leaves its card', (tester) async {
      server.reply('/v1/leaderboard', [boardOn]);
      await pumpClass(tester);
      await tester.tapKey(ServantCohortContentKeys.leaderboardCard);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(
        find.byKey(ServantCohortContentKeys.leaderboardCard),
        findsOneWidget,
      );
    });

    testWidgets('an «off» that answers while the board is being left closes '
        'nothing more', (tester) async {
      final answer = Completer<FakeCoreReply>();
      server.reply('/v1/leaderboard', [answer.future]);
      final router = await pumpClass(tester);
      await tester.tap(find.byKey(ServantCohortContentKeys.leaderboardCard));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byType(BackButton));
      await tester.pump();
      answer.complete(FakeCoreReply.error(403, 'feature_disabled'));
      await tester.pumpAndSettle();

      expect(router.stack, const [under, ServantClassRoute()]);
    });

    testWidgets('two taps on the board card open one board', (tester) async {
      server.reply('/v1/leaderboard', [boardOn]);
      final router = await pumpClass(tester);

      await tester.tap(find.byKey(ServantCohortContentKeys.leaderboardCard));
      await tester.tap(find.byKey(ServantCohortContentKeys.leaderboardCard));
      await tester.pumpAndSettle();

      expect(router.stack, const [
        under,
        ServantClassRoute(),
        ServantLeaderboardRoute(cohort: classCohort),
      ]);
    });

    testWidgets('the board is first asked for the year of the class', (
      tester,
    ) async {
      server.reply('/v1/leaderboard', [boardOn]);
      await pumpClass(tester);

      await tester.tapKey(ServantCohortContentKeys.leaderboardCard);

      expect(
        server.requestsTo('/v1/leaderboard').first.uri.queryParameters,
        containsPair('study_year', '${classCohort.studyYear}'),
      );
    });

    testWidgets('another year whose board is off keeps the board and the '
        'card', (tester) async {
      server.reply('/v1/leaderboard', [
        const FakeCoreReply(200, {
          'period': 'year',
          'study_years': [4, 5],
          'items': <Object>[],
        }),
        FakeCoreReply.error(403, 'feature_disabled'),
      ]);
      final router = await pumpClass(tester);
      await tester.tapKey(ServantCohortContentKeys.leaderboardCard);

      await tester.tapKey(ServantLeaderboardFiltersKeys.studyYearFor(5));

      expect(router.stack.last, isA<ServantLeaderboardRoute>());
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ServantCohortContentKeys.leaderboardCard),
        findsOneWidget,
      );
    });

    testWidgets('two taps on a member open one page', (tester) async {
      server.reply('/v1/cohorts/cohort-1/summary', [
        const FakeCoreReply(200, {
          'cohort_id': 'cohort-1',
          'day': '2026-12-01',
          'items': [
            {'person_ref': 'person-1', 'linked': true},
          ],
        }),
      ]);
      final router = await pumpClass(tester);
      final tile = find.byKey(ServantMemberTileKeys.selfFor('person-1'));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();

      await tester.tap(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(router.stack.whereType<ServantMemberRoute>(), hasLength(1));
    });

    testWidgets('a board closing after «فصلي» is gone touches nothing', (
      tester,
    ) async {
      server.reply('/v1/leaderboard', [boardOn]);
      final router = await pumpClass(tester);
      await tester.tapKey(ServantCohortContentKeys.leaderboardCard);
      await tester.pumpWidget(const SizedBox());

      await router.pop(ServantLeaderboardOutcome.featureDisabled);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

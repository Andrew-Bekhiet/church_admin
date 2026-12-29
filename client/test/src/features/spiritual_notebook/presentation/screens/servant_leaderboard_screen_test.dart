import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_leaderboard_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_board.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/latin_digits.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    studyYear: 4,
  );

  setUpAll(() => registerFallbackValue(<String>[]));

  setUp(() {
    final server = FakeCoreServer()
      ..reply('/v1/leaderboard', [
        const FakeCoreReply(200, {
          'period': 'year',
          'study_years': [4],
          'rules': {'mark': 1, 'complete_day': 2, 'finished_book': 10},
          'items': [
            {
              'rank': 1,
              'name': 'مينا عادل',
              'points': 135,
              'parts': {
                'items_done': 75,
                'items_points': 75,
                'complete_days': 20,
                'complete_days_points': 40,
                'books': 2,
                'books_points': 20,
              },
            },
          ],
        }),
      ]);
    final resolver = MockPersonDirectoryResolver();
    when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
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
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  testWidgets('the points board holds its place while it is read', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      ServantLeaderboardScreen(
        cohort: classCohort,
        onOwnYearDisabled: () {},
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(ServantLeaderboardScreenKeys.loading),
        matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
  });

  group('The points board writes every number in Arabic-Indic digits', () {
    testWidgets('in how the points are counted', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantLeaderboardScreen(
          cohort: classCohort,
          onOwnYearDisabled: () {},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantLeaderboardScreenKeys.rulesButton));
      await tester.pumpAndSettle();

      expect(LatinDigits.textsUnder(tester, find.byType(BottomSheet)), isEmpty);
    });

    testWidgets("in where a member's points come from", (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantLeaderboardScreen(
          cohort: classCohort,
          onOwnYearDisabled: () {},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantLeaderboardBoardKeys.rowFor(0)));
      await tester.pumpAndSettle();

      expect(LatinDigits.textsUnder(tester, find.byType(BottomSheet)), isEmpty);
    });
  });
}

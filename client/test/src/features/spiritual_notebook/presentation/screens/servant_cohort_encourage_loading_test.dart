import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/encouragement_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_cohort_follow_up_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

/// Encouraging everyone who needs it, while it is being sent.
void main() {
  const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const path = '/v1/cohorts/cohort-1/encourage';

  setUpAll(() => registerFallbackValue(<String>[]));
  tearDown(defaultTearDown);

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testWidgets('the button turns and sends once until $end', (tester) async {
      final answer = Completer<FakeCoreReply>();
      final server = FakeCoreServer()
        ..reply('/v1/cohorts/cohort-1/summary', [
          const FakeCoreReply(200, {
            'cohort_id': 'cohort-1',
            'day': '2026-12-01',
            'items': [
              {
                'person_ref': 'person-1',
                'linked': true,
                'needs_encouragement': true,
              },
            ],
          }),
        ])
        ..reply(path, [answer.future]);
      final resolver = MockPersonDirectoryResolver();
      when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
      final bootstrap = MockSpiritualNotebookBootstrapCubit();
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [cohort],
          selectedCohort: cohort,
        ),
      );
      initGlobalProviderContainer([
        coreSupervisionApiProvider.overrideWithValue(
          CoreSupervisionApi(http: server.httpClient),
        ),
        personDirectoryResolverProvider.overrideWithValue(resolver),
        featureFlagsRepoProvider.overrideWithValue(
          FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
        ),
      ]);
      await SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider<SpiritualNotebookBootstrapCubit>.value(
          value: bootstrap,
          child: ServantCohortFollowUpView(
            cohort: cohort,
            onSummaryLoaded: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.byKey(ServantCohortContentKeys.encourageAllButton);
      final size = tester.getSize(button);

      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(EncouragementSheetKeys.presetFor(0)));
      await tester.tap(find.byKey(EncouragementSheetKeys.sendButton));
      await tester.pump(const Duration(seconds: 1));

      final spinner = find.byKey(ServantCohortContentKeys.encourageAllProgress);
      expect(spinner, findsOneWidget);
      expect(tester.getSize(button), size);
      await tester.tap(button, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(EncouragementSheetKeys.sendButton), findsNothing);

      answer.complete(
        succeeds
            ? const FakeCoreReply(200, {
                'sent': ['person-1'],
                'skipped': <Object>[],
              })
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(server.requestsTo(path), hasLength(1));
    });
  }
}

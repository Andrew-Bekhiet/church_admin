import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/encouragement_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_cohort_follow_up_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  const sentTo = ['person-1', 'person-2', 'person-3'];
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  setUpAll(() => registerFallbackValue(<String>[]));
  setUp(() {
    final server = FakeCoreServer()
      ..reply('/v1/cohorts/cohort-1/summary', [
        FakeCoreReply(200, {
          'cohort_id': 'cohort-1',
          'day': '2026-12-01',
          'items': [
            for (final ref in sentTo)
              {'person_ref': ref, 'linked': true, 'needs_encouragement': true},
          ],
        }),
      ])
      ..reply('/v1/cohorts/cohort-1/encourage', [
        const FakeCoreReply(200, {'sent': sentTo, 'skipped': []}),
      ]);
    final resolver = MockPersonDirectoryResolver();
    when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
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
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> openEncourageAll(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider<SpiritualNotebookBootstrapCubit>.value(
        value: bootstrap,
        child: ServantCohortFollowUpView(
          cohort: classCohort,
          onSummaryLoaded: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ServantCohortContentKeys.encourageAllButton));
    await tester.pumpAndSettle();
  }

  testWidgets('«شجّع المحتاجين» opens a sheet titled for everyone who needs '
      'it', (tester) async {
    await openEncourageAll(tester);

    expect(
      tester.widget<Text>(find.byKey(EncouragementSheetKeys.title)).data,
      'تشجيع لكل اللي محتاجين تشجيع',
    );
  });

  testWidgets('the encouragement sent to the class is counted in Arabic '
      'digits', (tester) async {
    await openEncourageAll(tester);
    await tester.tap(find.byKey(EncouragementSheetKeys.presetFor(0)));
    await tester.tap(find.byKey(EncouragementSheetKeys.sendButton));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(LatinDigits.textsUnder(tester, find.byType(SnackBar)), isEmpty);
  });
}

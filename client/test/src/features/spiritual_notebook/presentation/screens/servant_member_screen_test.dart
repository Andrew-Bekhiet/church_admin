import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// A cohort member's page, «الكراسة», read from the Core.
void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
  );
  const markedDay = '2026-11-25';
  late FakeCoreServer server;

  setUp(() {
    server = FakeCoreServer()
      ..reply('/v1/people/${person.personRef}/summary', [
        FakeCoreReply(200, {'person_ref': person.personRef, 'linked': true}),
      ])
      ..reply('/v1/people/${person.personRef}/days', [
        const FakeCoreReply(200, {
          'items': [
            {'day': markedDay, 'complete': true, 'marked': true},
          ],
        }),
      ])
      ..reply('/v1/people/${person.personRef}/medals', [
        const FakeCoreReply(200, {}),
      ])
      ..reply('/v1/people/${person.personRef}/days/$markedDay', [
        const FakeCoreReply(200, {'day': markedDay, 'items': []}),
      ]);
    final bootstrap = MockSpiritualNotebookBootstrapCubit();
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
            config: CoreApiConfig(baseUri: FakeCoreServer.baseUri),
          ),
        ),
      ),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  testWidgets("a day's marks are titled with its date, left to right", (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantMemberScreen(cohort: classCohort, person: person),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ServantWeekStripDayKeys.numberFor(markedDay)));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(ServantMemberScreenKeys.dayMarksTitle))
          .data,
      'علامات يوم ${markedDay.leftToRightDate}',
    );
  });
}

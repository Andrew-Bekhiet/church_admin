import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// A member's rule and level: the days they start from read left to right,
/// in a right-to-left line.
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
  const effectiveDate = '2026-11-21';
  const upcomingDate = '2026-12-14';
  const levelSince = '2026-12-09';
  const rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'servant',
    effectiveDate: effectiveDate,
    weekdays: [],
    offeredItems: [],
    upcoming: RuleView(
      source: RuleSource.personal,
      setByKind: 'servant',
      effectiveDate: upcomingDate,
      weekdays: [],
      offeredItems: [],
    ),
  );

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  tearDown(defaultTearDown);

  group('ServantMemberRuleView', () {
    testWidgets('the rule says from which day it applies, left to right', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: rule, canSetRule: false),
        ),
      );

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.ruleSince),
        'من يوم: ${effectiveDate.leftToRightDate}',
      );
    });

    testWidgets('the next rule says from which day it starts, left to right', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: rule, canSetRule: false),
        ),
      );

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.upcomingRuleStart),
        'قانون جديد يبدأ من ${upcomingDate.leftToRightDate}',
      );
    });
  });

  group('ServantMemberRuleScreen', () {
    testWidgets('a saved level says from which day it starts, left to right', (
      tester,
    ) async {
      final server = FakeCoreServer()
        ..reply('/v1/people/${person.personRef}/rule', [
          const FakeCoreReply(200, {
            'source': 'personal',
            'effective_date': effectiveDate,
          }),
        ])
        ..reply('/v1/people/${person.personRef}/level', [
          const FakeCoreReply(200, {
            'level': 1,
            'part': 1,
            'level_since': levelSince,
          }),
        ]);
      final authBloc = MockAuthBloc();
      when(() => authBloc.currentUserData).thenReturn(
        User(
          uid: 'servant-1',
          name: 'خادم',
          person: Person(id: 'servant-person-1', name: 'مينا عادل'),
          permissions: const PermissionsSet.fromSet({
            UserPermission.approved,
            UserPermission.readAllData,
            UserPermission.writeAllData,
          }),
        ),
      );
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
        authBlocProvider.overrideWithValue(authBloc),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
        featureFlagsRepoProvider.overrideWithValue(
          FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
        ),
      ]);

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleScreen(
          person: person,
          cohort: classCohort,
          level: 1,
          part: 1,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ServantMemberRuleScreenKeys.levelButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.outcome),
        'تم تحديث المستوى ويبدأ من ${levelSince.leftToRightDate}',
      );
    });
  });
}

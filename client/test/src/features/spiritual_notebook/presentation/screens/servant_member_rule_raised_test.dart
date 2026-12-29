import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// A member's item whose target his class's `add` rule raised: the rule
/// says so, and his own rule keeps his own target.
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
  const ownTarget = 3;
  const raisedBible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 9,
    core: true,
    source: ItemSource(kind: RuleSource.personal),
    ownTarget: ownTarget,
    raisedBy: ItemSource(
      kind: RuleSource.cohort,
      cohortId: 'cohort-1',
      cohortName: 'رابعة',
      ruleId: 'rule-1',
    ),
  );
  const rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    effectiveDate: effectiveDate,
    fullRuleSource: ItemSource(kind: RuleSource.personal),
    offeredItems: [],
    weekdays: [
      RuleWeekday(weekday: 0, items: [raisedBible]),
    ],
  );

  tearDown(defaultTearDown);

  testWidgets('a raised item says which rule raised it and to what', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      ServantMemberRuleView(
        state: const ServantMemberRuleLoaded(
          today: CairoDay(year: 2026, month: 12, day: 1),
          rule: rule,
          canSetRule: false,
        ),
        displayName: person.displayName,
        knownCohorts: const [classCohort],
      ),
    );

    expect(
      tester
          .widget<Text>(
            find.byKey(RuleEntryTileKeys.raisedFor(raisedBible.key)),
          )
          .data,
      raisedBible.raisedIn(t, known: const [classCohort]),
    );
  });

  testWidgets('saving his rule sends his own target, not the raised one', (
    tester,
  ) async {
    final rulePath = '/v1/people/${person.personRef}/rule';
    final server = FakeCoreServer()
      ..reply(rulePath, [
        FakeCoreReply(200, {
          'source': 'personal',
          'effective_date': effectiveDate,
          'full_rule_source': {'kind': 'personal'},
          'offered_items': [
            {'key': raisedBible.key, 'type': 'count', 'target': 2},
          ],
          'weekdays': [
            {
              'weekday': 0,
              'items': [
                {
                  'key': raisedBible.key,
                  'type': 'count',
                  'target': raisedBible.target,
                  'own_target': ownTarget,
                  'source': {'kind': 'personal'},
                  'raised_by': {
                    'kind': 'cohort',
                    'cohort_id': classCohort.id,
                    'cohort_name': 'رابعة',
                    'rule_id': 'rule-1',
                  },
                },
              ],
            },
          ],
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
        CoreSupervisionApi(http: server.httpClient),
      ),
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      authBlocProvider.overrideWithValue(authBloc),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
      ),
    ]);
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantMemberRuleScreen(person: person, cohort: classCohort),
    );
    await tester.pumpAndSettle();
    await tester.tapKey(RuleSaveBarKeys.save);

    final sent = server
        .requestsTo(rulePath)
        .where((request) => request.method == 'PUT')
        .single
        .data;
    expect(
      [
        if (sent case {'weekdays': final List<Object?> days})
          for (final day in days)
            if (day case {'items': final List<Object?> items})
              for (final item in items)
                if (item case {'key': final Object key, 'target': final target})
                  (key, target),
      ],
      [(raisedBible.key, ownTarget)],
    );
  });
}

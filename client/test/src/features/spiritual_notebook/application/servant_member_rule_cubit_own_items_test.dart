import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/fake_core_server.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  late FakeCoreServer server;

  setUp(() => server = FakeCoreServer());

  ServantMemberRuleCubit buildCubit() {
    const rule = <String, dynamic>{
      'source': 'personal',
      'weekdays': [
        {
          'weekday': 0,
          'items': [
            {'key': 'prayer_prime', 'type': 'check', 'target': 1},
          ],
        },
      ],
      'own_weekdays': [
        {
          'weekday': 0,
          'items': [
            {
              'key': 'c_0a1b2c3d',
              'title': 'زيارة مريض',
              'source': {'kind': 'own'},
            },
          ],
        },
      ],
    };
    server.reply('/v1/people/person-1/rule', const [
      FakeCoreReply(200, rule),
      FakeCoreReply(200, rule),
    ]);

    return ServantMemberRuleCubit(
      personRef: 'person-1',
      cohort: const CoreCohort(
        id: 'cohort-1',
        ref: 'cls:class-1',
        name: 'فصل رابعة',
        kind: CoreCohortKind.classCohort,
        parentRef: 'svc:service-1',
        deleted: false,
      ),
      supervisionApi: CoreSupervisionApi(http: server.httpClient),
      groupRulesApi: MockCoreGroupRulesApi(),
      role: const CoreUserRole(
        isPriest: false,
        churchWide: {},
        byCohortRef: {
          'svc:service-1': {
            CoreServantPermission.view,
            CoreServantPermission.setRule,
          },
        },
      ),
      featureFlags: FakeFeatureFlagsRepo(
        enableSpiritualNotebookSupervision: true,
      ),
    );
  }

  blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
    'what he added for himself is in no entry to edit and is no unsaved '
    'change',
    build: buildCubit,
    act: (cubit) => cubit.loadRule(),
    verify: (cubit) => expect(
      cubit.state,
      isA<ServantMemberRuleLoaded>()
          .having((loaded) => loaded.hasUnsavedChanges, 'unsaved', isFalse)
          .having(
            (loaded) => loaded.entries.map((entry) => entry.item.key),
            'entries',
            ['prayer_prime'],
          ),
    ),
  );

  blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
    "saving a member's rule leaves out what he added for himself",
    build: buildCubit,
    act: (cubit) async {
      await cubit.loadRule();
      cubit.editItem(
        const SetRuleItem(
          RuleItem(
            key: 'prayer_prime',
            type: CoreItemType.check,
            target: 1,
            core: true,
          ),
          {CoreWeekday.sunday, CoreWeekday.monday},
        ),
      );
      await cubit.saveRule();
    },
    verify: (_) {
      final sent = server
          .requestsTo('/v1/people/person-1/rule')
          .singleWhere((request) => request.method == 'PUT');
      final body = sent.data as Map;
      expect(
        [
          for (final day in body['weekdays'] as List)
            for (final item in (day as Map)['items'] as List)
              (item as Map)['key'],
        ],
        ['prayer_prime', 'prayer_prime'],
      );
      expect(body.containsKey('own_weekdays'), isFalse);
    },
  );
}

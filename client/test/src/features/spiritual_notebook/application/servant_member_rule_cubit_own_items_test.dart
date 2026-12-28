import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/fake_core_server.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  late FakeCoreServer server;

  setUp(() => server = FakeCoreServer());

  blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
    "saving a member's rule leaves out what he added for himself",
    build: () {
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
    },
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

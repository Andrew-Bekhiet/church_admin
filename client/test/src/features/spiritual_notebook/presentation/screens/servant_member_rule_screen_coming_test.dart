import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_locked_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_rule_screen_harness.dart';
import '../../support/tap_key.dart';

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
  const classItem = 'prayer_prime';
  const serviceItem = 'bible';
  final noon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));

  late MemberRuleScreenHarness harness;

  Map<String, Object> itemFrom(String key, String cohortId, String name) => {
    'key': key,
    'type': 'check',
    'target': 1,
    'source': {'kind': 'cohort', 'cohort_id': cohortId, 'cohort_name': name},
  };

  setUp(() {
    harness = MemberRuleScreenHarness(
      person: person,
      cohort: classCohort,
      permissions: const {
        UserPermission.approved,
        UserPermission.readAllData,
        UserPermission.writeAllData,
      },
    );
    harness.server.reply(harness.rulePath, [
      FakeCoreReply(200, {
        'source': 'personal',
        'weekdays': [
          {
            'weekday': 0,
            'items': [
              itemFrom(classItem, classCohort.id, 'رابعة'),
              itemFrom(serviceItem, 'service-1', 'إعدادي'),
            ],
          },
        ],
        'upcoming': {'source': 'personal', 'effective_date': '2026-12-23'},
      }),
    ]);
  });

  tearDown(defaultTearDown);

  group('ServantMemberRuleScreen', () {
    testWidgets('locked items from two rules each name their own', (
      tester,
    ) async {
      await withClock(noon, () => harness.pumpScreen(tester));

      expect(
        find.byKey(RuleLockedItemsKeys.sourceFor(classItem)),
        findsOneWidget,
      );
      expect(
        find.byKey(RuleLockedItemsKeys.sourceFor(serviceItem)),
        findsOneWidget,
      );
    });

    testWidgets("a day the coming rule is in force shows none of today's "
        'locked items', (tester) async {
      await withClock(noon, () async {
        await harness.pumpScreen(tester);
        await tester.tapKey(RuleStartChipsKeys.tomorrow);
      });

      expect(find.byKey(ServantMemberRuleScreenKeys.groupItems), findsNothing);
    });
  });
}

import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_locked_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_section_title.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_rule_screen_harness.dart';

void main() {
  const ownKey = 'c_0a1b2c3d';

  MemberRuleScreenHarness harnessWith(Set<UserPermission> permissions) =>
      MemberRuleScreenHarness(
        person: const ResolvedPersonInfo(
          personRef: 'person-1',
          displayName: 'ماركو مينا',
        ),
        cohort: const CoreCohort(
          id: 'cohort-1',
          ref: 'cls:class-1',
          name: 'فصل رابعة',
          kind: CoreCohortKind.classCohort,
          deleted: false,
          canSetRule: true,
        ),
        permissions: permissions,
      );

  Map<String, Object?> ruleWith({required bool hasOwn}) => {
    'source': 'personal',
    'weekdays': [
      {
        'weekday': 0,
        'items': [
          {'key': 'prayer_prime', 'type': 'check', 'target': 1},
        ],
      },
    ],
    if (hasOwn)
      'own_weekdays': [
        {
          'weekday': 0,
          'items': [
            {
              'key': ownKey,
              'title': 'زيارة مريض',
              'type': 'check',
              'target': 1,
              'source': {'kind': 'own'},
            },
          ],
        },
      ],
  };

  setUpAll(() => initializeDateFormatting('ar_EG'));
  tearDown(defaultTearDown);

  Future<void> pump(
    WidgetTester tester,
    MemberRuleScreenHarness harness, {
    required bool hasOwn,
  }) async {
    harness.server.reply(harness.rulePath, [
      FakeCoreReply(200, ruleWith(hasOwn: hasOwn)),
    ]);
    await harness.pumpScreen(tester);
  }

  for (final (role, permissions, shownRule) in [
    (
      'a servant who may change it',
      {
        UserPermission.approved,
        UserPermission.readAllData,
        UserPermission.writeAllData,
      },
      ServantMemberRuleScreenKeys.editor,
    ),
    (
      'a servant who only reads it',
      {UserPermission.approved, UserPermission.readAllData},
      ServantMemberRuleScreenKeys.readOnlyRule,
    ),
  ]) {
    testWidgets('to $role, what he added for himself stands once, locked, '
        'under his rule', (tester) async {
      await pump(tester, harnessWith(permissions), hasOwn: true);

      expect(find.byKey(RuleLockedItemsKeys.itemFor(ownKey)), findsOneWidget);
      expect(find.byKey(RuleEntryTileKeys.tileFor(ownKey)), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(ServantMemberRuleScreenKeys.ownItems)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byKey(shownRule)).dy,
        ),
      );
      expect(
        tester.textIn(
          find.descendant(
            of: find.byKey(ServantMemberRuleScreenKeys.ownItems),
            matching: find.byKey(RuleSectionTitleKeys.title),
          ),
        ),
        'ضافه لنفسه',
      );
      expect(
        tester.widget<Text>(find.byKey(RuleLockedItemsKeys.whyLocked)).data,
        'هو اللي ضافها لنفسه، ومش بتتغير من هنا.',
      );
    });
  }

  testWidgets('a member who added nothing has no section for it', (
    tester,
  ) async {
    await pump(
      tester,
      harnessWith({UserPermission.approved, UserPermission.readAllData}),
      hasOwn: false,
    );

    expect(find.byKey(ServantMemberRuleScreenKeys.ownItems), findsNothing);
  });
}

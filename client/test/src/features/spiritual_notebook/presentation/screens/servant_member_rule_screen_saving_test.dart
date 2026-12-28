import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/choose_first_level.dart';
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
  const effectiveDate = '2026-11-21';
  const levelSince = '2026-12-09';
  const ownPrayerKey = 'prayer_prime';
  const classReadingKey = 'r_0000abcd';
  final rulePath = '/v1/people/${person.personRef}/rule';

  late MemberRuleScreenHarness harness;
  late FakeCoreServer server;

  /// The body of the one rule the screen saved.
  Object? sentRule() => server
      .requestsTo(rulePath)
      .where((request) => request.method == 'PUT')
      .single
      .data;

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
    server = harness.server;
  });

  tearDown(defaultTearDown);

  group('ServantMemberRuleScreen', () {
    testWidgets('his rule holds its place while it is read', (tester) async {
      server.reply(rulePath, [Completer<FakeCoreReply>().future]);

      await harness.pumpScreen(tester, disableAnimations: true);

      expect(
        find.descendant(
          of: find.byKey(ServantMemberRuleScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a saved level says from which day it starts, left to right', (
      tester,
    ) async {
      server
        ..reply(rulePath, [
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
      await harness.pumpScreen(tester, isUnlinked: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.levelButton);
      await tester.chooseFirstLevel();
      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberRuleScreenKeys.outcome))
            .data,
        'تم تحديث المستوى ويبدأ من ${levelSince.leftToRightDate}',
      );
    });

    testWidgets('saving his rule keeps out what his class adds on top', (
      tester,
    ) async {
      server.reply(rulePath, [
        FakeCoreReply(200, {
          'source': 'personal',
          'effective_date': effectiveDate,
          'full_rule_source': {'kind': 'personal'},
          'offered_items': [
            {'key': ownPrayerKey, 'type': 'check', 'target': 1},
          ],
          'weekdays': [
            {
              'weekday': 0,
              'items': [
                {
                  'key': ownPrayerKey,
                  'type': 'check',
                  'target': 1,
                  'source': {'kind': 'personal'},
                },
                {
                  'key': classReadingKey,
                  'type': 'count',
                  'target': 1,
                  'reading': {
                    'book': 'ACT',
                    'from_chapter': 1,
                    'to_chapter': 28,
                    'start_date': effectiveDate,
                  },
                  'source': {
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
      await harness.pumpScreen(tester);
      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        [
          if (sentRule() case {'weekdays': final List<Object?> days})
            for (final day in days)
              if (day case {'items': final List<Object?> items})
                for (final item in items)
                  if (item case {'key': final Object key}) key,
        ],
        [ownPrayerKey],
      );
    });
  });

  group('ServantMemberRuleScreen «ضيف بند»', () {
    setUp(
      () => server.reply(rulePath, [
        FakeCoreReply(200, {
          'source': 'personal',
          'effective_date': effectiveDate,
          'full_rule_source': {'kind': 'personal'},
          'offered_items': [
            {'key': ownPrayerKey, 'type': 'check', 'target': 1},
          ],
          'weekdays': [
            for (int day = 0; day < 7; day++)
              {
                'weekday': day,
                'items': [
                  {'key': ownPrayerKey, 'type': 'check', 'target': 1},
                ],
              },
          ],
        }),
      ]),
    );

    testWidgets('a free item added with «ضيف بند» is sent on every day of his '
        'rule', (tester) async {
      const title = 'زيارة';
      await harness.pumpScreen(tester, groupRulesOn: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
      await tester.tapKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom),
      );
      await tester.enterText(find.byKey(CustomItemFormKeys.title), title);
      await tester.tapKey(CustomItemFormKeys.submit);
      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        [
          if (sentRule() case {'weekdays': final List<Object?> days})
            for (final day in days)
              if (day case {'items': final List<Object?> items})
                for (final item in items)
                  if (item case {'custom': {'title': final Object title}})
                    title,
        ],
        List.filled(7, title),
      );
    });

    testWidgets('with group rules off his editor offers no «ضيف بند»', (
      tester,
    ) async {
      await harness.pumpScreen(tester);

      expect(find.byKey(ServantMemberRuleScreenKeys.addItem), findsNothing);
    });

    testWidgets('«بكرة» saved at night is the day after the Cairo day', (
      tester,
    ) async {
      server.reply(rulePath, [
        const FakeCoreReply(200, {'source': 'personal'}),
      ]);

      await withClock(
        Clock.fixed(DateTime.utc(2026, 11, 30, 22, 30)),
        () async {
          await harness.pumpScreen(tester);
          await tester.tapKey(RuleStartChipsKeys.tomorrow);
          await tester.tapKey(RuleSaveBarKeys.save);
        },
      );

      expect(sentRule(), containsPair('effective_date', '2026-12-02'));
    });
  });
}

import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_add_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tile.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const rulesPath = '/v1/cohorts/cohort-1/rules';
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 2,
    core: true,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  final ruleJson = <String, Object?>{
    'id': 'rule-1',
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2026-12-01',
    'ends_on': null,
    'can_edit': true,
    'reaches': 28,
    'current': {
      'effective_date': '2026-12-01',
      'weekdays': [
        {
          'weekday': 4,
          'items': [
            {'key': 'bible', 'type': 'count', 'target': 3, 'core': true},
          ],
        },
      ],
    },
    'next': null,
  };

  late GroupRuleEditorScreenHarness harness;
  late FakeCoreServer server;

  Future<void> pumpEditor(
    WidgetTester tester, {
    CoreCohort cohort = classCohort,
    GroupRule? rule,
    List<RuleItem> offered = const [bible, prime],
  }) => harness.pumpEditor(
    tester,
    cohort: cohort,
    rule: rule,
    offered: offered,
  );

  setUp(() {
    harness = GroupRuleEditorScreenHarness();
    server = harness.server;
  });
  tearDown(defaultTearDown);

  testWidgets('a rule with no item says how to add the first', (tester) async {
    await withClock(noon, () => pumpEditor(tester));

    expect(find.byKey(GroupRuleEditorViewKeys.noItemsYet), findsOneWidget);
  });

  testWidgets('an item taken out in its sheet stays a tile and is not sent', (
    tester,
  ) async {
    server.reply('$rulesPath/rule-1', [FakeCoreReply(200, ruleJson)]);
    await withClock(noon, () async {
      await pumpEditor(tester, rule: GroupRule.fromJson(ruleJson));
      await tester.tapKey(RuleEntryTileKeys.tileFor(bible.key));
      await tester.tapKey(RuleItemSheetKeys.remove);
      expect(find.byKey(RuleEntryTileKeys.tileFor(bible.key)), findsOneWidget);
      await tester.chooseKind(GroupRuleMode.replace);
      await tester.saveAndConfirm();
    });

    final body = server.requestsTo('$rulesPath/rule-1').single.data as Map;
    expect(
      [
        for (final day in body['weekdays'] as List)
          for (final item in (day as Map)['items'] as List)
            (item as Map)['key'],
      ],
      everyElement(prime.key),
    );
  });

  testWidgets('an item taken out and tapped back keeps its days and numbers', (
    tester,
  ) async {
    const metanoia = {'key': 'metanoia', 'type': 'count', 'core': false};
    final weekdays = [
      {
        'weekday': 1,
        'items': [
          {...metanoia, 'target': 10},
        ],
      },
      {
        'weekday': 3,
        'items': [
          {...metanoia, 'target': 20},
        ],
      },
    ];
    server.reply('$rulesPath/rule-1', [FakeCoreReply(200, ruleJson)]);
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({
          ...ruleJson,
          'current': {'effective_date': '2026-12-01', 'weekdays': weekdays},
        }),
      );
      await tester.tapKey(RuleEntryTileKeys.tileFor('metanoia'));
      await tester.tapKey(RuleItemSheetKeys.remove);
      await tester.tapKey(RuleEntryTileKeys.tileFor('metanoia'));
      await tester.tapKey(RuleItemSheetKeys.done);
      await tester.saveAndConfirm();
    });

    final body = server.requestsTo('$rulesPath/rule-1').single.data as Map;
    expect(
      [
        for (final day in body['weekdays'] as List)
          for (final item in (day as Map)['items'] as List)
            (day['weekday'], (item as Map)['target']),
      ],
      [(1, 10), (3, 20)],
    );
  });

  testWidgets('a second activation of an item opens no second sheet', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    final open = tester
        .widget<RuleTile>(find.byKey(RuleEntryTileKeys.tileFor(bible.key)))
        .onTap;

    open?.call();
    open?.call();
    await tester.pumpAndSettle();

    expect(find.byKey(RuleItemSheetKeys.self), findsOneWidget);
  });

  testWidgets('a second activation of «ضيف بند» opens no second sheet', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    final open = tester
        .widget<RuleAddItemButton>(find.byKey(GroupRuleEditorViewKeys.addItem))
        .onPressed;

    open?.call();
    open?.call();
    await tester.pumpAndSettle();

    expect(
      find.byKey(AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom)),
      findsOneWidget,
    );
  });

  testWidgets('the reading form asks for the books, and says when they could '
      'not be read', (tester) async {
    const booksPath = '/v1/bible/books';
    server.reply(booksPath, [const FakeCoreReply.offline()]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await tester.tapKey(GroupRuleEditorViewKeys.addItem);
      await tester.tapKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.reading),
      );
    });

    expect(server.requestsTo(booksPath), hasLength(1));
    expect(find.byKey(ReadingItemFormKeys.retryBooks), findsOneWidget);
  });
}

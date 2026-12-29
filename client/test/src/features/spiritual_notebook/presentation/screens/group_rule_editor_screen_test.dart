import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const rulesPath = '/v1/cohorts/cohort-1/rules';
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
    canSetRule: true,
    canSetServantsRule: true,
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
  late List<GroupRule> saved;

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

  List<RuleEntry> entries(WidgetTester tester) => tester
      .widget<GroupRuleEditorView>(
        find.byKey(GroupRuleEditorScreenKeys.content),
      )
      .state
      .draft
      .entries;

  setUp(() {
    harness = GroupRuleEditorScreenHarness();
    server = harness.server;
    saved = harness.saved;
  });
  tearDown(defaultTearDown);

  testWidgets('«قانون كامل» has the stage program items on every day', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    await tester.chooseKind(GroupRuleMode.replace);

    expect(
      tester.textOf(RuleEntryTileKeys.daysFor(bible.key)),
      'كل يوم',
    );
  });

  testWidgets('a free item added through «ضيف بند» is listed by its title', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    await tester.addFreeItem('صلاة للفصل');

    final added = entries(tester).whereType<HeldRuleEntry>().single.item;
    expect(
      tester.textOf(RuleEntryTileKeys.nameFor(added.key)),
      'صلاة للفصل',
    );
  });

  testWidgets('«لمين؟» is asked on a service', (tester) async {
    await withClock(noon, () async {
      await pumpEditor(tester, cohort: service);
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
    });

    expect(
      tester
          .widget<NotebookChoiceChip>(
            find.byKey(
              GroupRuleSettingsSheetKeys.audienceFor(GroupAudience.servants),
            ),
          )
          .onSelected,
      isNotNull,
    );
  });

  testWidgets('who a class rule reaches shows, and cannot change', (
    tester,
  ) async {
    await withClock(noon, () async {
      await pumpEditor(tester);
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
    });

    expect(
      tester.textOf(GroupRuleSettingsSheetKeys.fixedAudiences),
      'المخدومين',
    );
    expect(
      find.byKey(
        GroupRuleSettingsSheetKeys.audienceFor(GroupAudience.members),
      ),
      findsNothing,
    );
  });

  testWidgets('saving with no item says so beside the items and asks '
      'nothing', (tester) async {
    await withClock(noon, () => pumpEditor(tester));
    await tester.tapKey(RuleSaveBarKeys.save);

    expect(
      tester.textOf(GroupRuleEditorViewKeys.itemsProblem),
      GroupRuleDraftProblem.noItems.message,
    );
    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    expect(server.requestsTo(rulesPath), isEmpty);
  });

  testWidgets('a new rule asks to reach the whole class before it is sent', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    await tester.addFreeItem('صلاة للفصل');
    await tester.tapKey(RuleSaveBarKeys.save);

    expect(tester.textOf(ConfirmationDialogKeys.title), 'هيوصل للفصل كله');
    expect(server.requestsTo(rulesPath), isEmpty);
  });

  testWidgets('a confirmed new rule is posted and handed back', (
    tester,
  ) async {
    server.reply(rulesPath, [FakeCoreReply(200, ruleJson)]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await tester.addFreeItem('صلاة للفصل');
      await tester.saveAndConfirm();
    });

    final body = server.requestsTo(rulesPath).single.data as Map;
    expect((body['mode'], body['starts_on']), ('add', today.wire));
    expect(saved.single.id, ruleJson['id']);
  });

  testWidgets('editing a rule asks with how many members it reaches', (
    tester,
  ) async {
    await withClock(
      noon,
      () => pumpEditor(tester, rule: GroupRule.fromJson(ruleJson)),
    );
    await tester.tapKey(RuleSaveBarKeys.save);

    expect(tester.textOf(ConfirmationDialogKeys.title), 'هيوصل لـ ٢٨ مخدوم');
  });

  testWidgets('a confirmed edit puts a new version of the same rule', (
    tester,
  ) async {
    server.reply('$rulesPath/rule-1', [FakeCoreReply(200, ruleJson)]);
    await withClock(noon, () async {
      await pumpEditor(tester, rule: GroupRule.fromJson(ruleJson));
      await tester.saveAndConfirm();
    });

    expect(server.requestsTo('$rulesPath/rule-1').single.method, 'PUT');
  });

  testWidgets('a refused save says beside the button that the feature is '
      'not there yet', (tester) async {
    server.reply(rulesPath, [FakeCoreReply.error(403, 'feature_disabled')]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await tester.addFreeItem('صلاة للفصل');
      await tester.saveAndConfirm();
    });

    expect(
      tester.textOf(RuleSaveBarKeys.error),
      CohortRulesScreen.featureOffMessage,
    );
    expect(saved, isEmpty);
  });

  testWidgets('saving again after a lost answer sends the same op_id', (
    tester,
  ) async {
    server.reply(rulesPath, [
      const FakeCoreReply.offline(),
      FakeCoreReply(200, ruleJson),
    ]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await tester.addFreeItem('صلاة للفصل');
      await tester.saveAndConfirm();
      await tester.saveAndConfirm();
    });

    expect(
      server.requestsTo(rulesPath).map((r) => (r.data as Map)['op_id']).toSet(),
      hasLength(1),
    );
  });

  testWidgets('an edit turned into «قانون كامل» says it becomes their whole '
      'rule', (tester) async {
    await withClock(noon, () async {
      await pumpEditor(tester, rule: GroupRule.fromJson(ruleJson));
      await tester.chooseKind(GroupRuleMode.replace);
      await tester.tapKey(RuleSaveBarKeys.save);
    });

    expect(
      tester.textOf(ConfirmationDialogKeys.explanation),
      'ده هيبقى قانونهم كله.',
    );
  });

  testWidgets('an edit turned into «زوّد بنود» asks with no line of its own, '
      'as a new rule does', (tester) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'mode': 'replace'}),
      );
      await tester.chooseKind(GroupRuleMode.add);
      await tester.tapKey(RuleSaveBarKeys.save);
    });

    expect(find.byKey(ConfirmationDialogKeys.explanation), findsNothing);
  });

  testWidgets('an edit picks its first day no earlier than the rule starts', (
    tester,
  ) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({
          ...ruleJson,
          'starts_on': '2026-12-20',
          'current': const {'effective_date': '2026-12-20', 'weekdays': []},
        }),
      );
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(RuleStartChipsKeys.otherDay);
    });

    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).firstDate,
      DateTime(2026, 12, 20),
    );
  });
}

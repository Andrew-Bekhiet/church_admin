import 'dart:async';

import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_add_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  setUp(() {
    harness = GroupRuleEditorScreenHarness();
    server = harness.server;
  });
  tearDown(defaultTearDown);

  testWidgets('while a save is on its way nothing can be changed, and leaving '
      'says it is being saved', (tester) async {
    final answer = Completer<FakeCoreReply>();
    server.reply('$rulesPath/rule-1', [answer.future]);
    await withClock(noon, () async {
      await pumpEditor(tester, rule: GroupRule.fromJson(ruleJson));
      await tester.tapKey(RuleSaveBarKeys.save);
      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pump(const Duration(seconds: 1));
    });

    await tester.tap(
      find.byKey(RuleEntryTileKeys.tileFor(bible.key)),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
    expect(
      (
        tester
            .widget<TextButton>(find.byKey(GroupRuleSettingsCardKeys.change))
            .onPressed,
        tester
            .widget<RuleAddItemButton>(
              find.byKey(GroupRuleEditorViewKeys.addItem),
            )
            .onPressed,
      ),
      (null, null),
    );

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.textOf(ConfirmationDialogKeys.title), 'القانون بيتحفظ');
    answer.complete(FakeCoreReply(200, ruleJson));
    await tester.pumpAndSettle();
  });

  testWidgets('back with another kind asks before it is lost', (tester) async {
    await withClock(
      noon,
      () => pumpEditor(tester, rule: GroupRule.fromJson(ruleJson)),
    );
    await withClock(noon, () => tester.chooseKind(GroupRuleMode.replace));

    await goBack(tester);

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
  });

  testWidgets('back with nothing changed asks nothing', (tester) async {
    await withClock(
      noon,
      () => pumpEditor(tester, rule: GroupRule.fromJson(ruleJson)),
    );

    await goBack(tester);

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
  });
}

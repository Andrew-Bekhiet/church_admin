import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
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
  });
  tearDown(defaultTearDown);

  testWidgets('a second activation of «تغيير» opens no second sheet', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    final open = tester
        .widget<TextButton>(find.byKey(GroupRuleSettingsCardKeys.change))
        .onPressed;

    open?.call();
    open?.call();
    await tester.pumpAndSettle();

    expect(find.byKey(GroupRuleSettingsSheetKeys.done), findsOneWidget);
  });

  testWidgets('a second activation of «تمام» leaves the editor open', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    await tester.tapKey(GroupRuleSettingsCardKeys.change);
    final done = tester
        .widget<FilledButton>(find.byKey(GroupRuleSettingsSheetKeys.done))
        .onPressed;

    done?.call();
    done?.call();
    await tester.pumpAndSettle();

    expect(find.byKey(GroupRuleSettingsSheetKeys.done), findsNothing);
    expect(find.byKey(GroupRuleEditorScreenKeys.content), findsOneWidget);
  });

  testWidgets('«مفتوح» takes the last day off', (tester) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'ends_on': '2026-12-31'}),
      );
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(GroupRuleSettingsSheetKeys.endOpen);
      await tester.tapKey(GroupRuleSettingsSheetKeys.done);
    });

    expect(
      tester.textOf(GroupRuleSettingsCardKeys.dates),
      'من النهارده، مفتوح',
    );
  });

  testWidgets('a last day years ahead still opens its calendar, on it', (
    tester,
  ) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'ends_on': '2029-12-01'}),
      );
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(GroupRuleSettingsSheetKeys.endOnDay);
    });

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).lastDate,
      DateTime(2029, 12),
    );
  });

  testWidgets('the chip of a last day in another year names the year', (
    tester,
  ) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'ends_on': '2028-12-10'}),
      );
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
    });

    expect(
      tester.textIn(find.byKey(GroupRuleSettingsSheetKeys.endOnDay)),
      '١٠ ديسمبر ٢٠٢٨',
    );
  });

  testWidgets('the calendar of the last day starts at the first day', (
    tester,
  ) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'starts_on': '2026-12-20'}),
      );
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(GroupRuleSettingsSheetKeys.endOnDay);
    });

    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).firstDate,
      DateTime(2026, 12, 20),
    );
  });

  testWidgets('a second activation of the last day opens no second calendar', (
    tester,
  ) async {
    await withClock(noon, () async {
      await pumpEditor(tester);
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      final pick = tester
          .widget<NotebookChoiceChip>(
            find.byKey(GroupRuleSettingsSheetKeys.endOnDay),
          )
          .onSelected;

      pick?.call(true);
      pick?.call(true);
      await tester.pumpAndSettle();
    });

    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('a screen reader meets «تغيير» as the one control of the card', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));

    expect(
      tester.getSemantics(find.byKey(GroupRuleSettingsCardKeys.kind)),
      isNot(isSemantics(hasTapAction: true)),
    );
    expect(
      tester.getSemantics(find.byKey(GroupRuleSettingsCardKeys.change)),
      isSemantics(isButton: true, hasTapAction: true),
    );
  });
}

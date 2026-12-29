import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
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

  setUp(() {
    harness = GroupRuleEditorScreenHarness();
    server = harness.server;
    saved = harness.saved;
  });
  tearDown(defaultTearDown);

  testWidgets('a last day before the first is said on the card and beside '
      '«لحد», after a try to save', (tester) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'ends_on': today.wire}),
      );
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(RuleStartChipsKeys.tomorrow);
      await tester.tapKey(GroupRuleSettingsSheetKeys.done);
    });
    expect(find.byKey(GroupRuleSettingsCardKeys.error), findsNothing);

    await tester.tapKey(RuleSaveBarKeys.save);

    expect(
      tester.textOf(GroupRuleSettingsCardKeys.error),
      GroupRuleDraftProblem.endsBeforeStart.message,
    );
    await tester.tapKey(GroupRuleSettingsCardKeys.change);
    expect(
      tester.textOf(GroupRuleSettingsSheetKeys.error),
      GroupRuleDraftProblem.endsBeforeStart.message,
    );
  });

  testWidgets('the save bar says how many the rule reaches', (tester) async {
    await withClock(
      noon,
      () => pumpEditor(tester, rule: GroupRule.fromJson(ruleJson)),
    );

    expect(tester.textOf(RuleSaveBarKeys.note), 'هيوصل لـ ٢٨ مخدوم');
  });

  testWidgets('a lost answer is said beside the button', (tester) async {
    server.reply(rulesPath, [const FakeCoreReply.offline()]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await tester.addFreeItem('صلاة للفصل');
      await tester.saveAndConfirm();
    });

    expect(find.byKey(RuleSaveBarKeys.error), findsOneWidget);
    expect(saved, isEmpty);
  });

  testWidgets('a second activation of the save button opens no second '
      'question', (tester) async {
    await withClock(
      noon,
      () => pumpEditor(tester, rule: GroupRule.fromJson(ruleJson)),
    );
    final save = tester
        .widget<FilledButton>(find.byKey(RuleSaveBarKeys.save))
        .onPressed;

    save?.call();
    save?.call();
    await tester.pumpAndSettle();

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
  });

  testWidgets('a second activation of the confirmation leaves the editor '
      'open', (tester) async {
    server.reply('$rulesPath/rule-1', [const FakeCoreReply.offline()]);
    await withClock(noon, () async {
      await pumpEditor(tester, rule: GroupRule.fromJson(ruleJson));
      await tester.tapKey(RuleSaveBarKeys.save);
      final confirm = tester
          .widget<FilledButton>(
            find.byKey(ConfirmationDialogKeys.confirmButton),
          )
          .onPressed;

      confirm?.call();
      confirm?.call();
      await tester.pumpAndSettle();
    });

    expect(find.byKey(GroupRuleEditorScreenKeys.content), findsOneWidget);
    expect(server.requestsTo('$rulesPath/rule-1'), hasLength(1));
  });

  for (final (size, scale) in const [
    (Size(360, 640), 1.0),
    (Size(320, 568), 2.0),
  ]) {
    for (final (what, key, ruleChange) in [
      (
        'the dates',
        GroupRuleSettingsCardKeys.error,
        <String, Object?>{'starts_on': '2026-12-20', 'ends_on': '2026-12-15'},
      ),
      ('the items', GroupRuleEditorViewKeys.itemsProblem, null),
    ]) {
      testWidgets('a refused save brings the words about $what into view at '
          '${size.width}x${size.height}, text $scale', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await withClock(noon, () async {
          await pumpEditor(
            tester,
            // Enough tiles that the top is far above the last of them.
            offered: [
              for (var i = 0; i < 24; i++)
                RuleItem(
                  key: 'c_0000000$i',
                  type: CoreItemType.check,
                  target: 1,
                  core: false,
                  title: 'بند $i',
                ),
            ],
            rule: ruleChange == null
                ? null
                : GroupRule.fromJson({...ruleJson, ...ruleChange}),
          );
          await tester.ensureVisible(
            find.byKey(GroupRuleEditorViewKeys.addItem),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(RuleSaveBarKeys.save));
          await tester.pumpAndSettle();
        });

        final page = tester.getRect(
          find.byKey(GroupRuleEditorScreenKeys.content),
        );
        final words = tester.getRect(find.byKey(key));
        expect(
          (words.top >= page.top, words.bottom <= page.bottom),
          (true, true),
          reason: '$words in $page',
        );
      });
    }
  }

  testWidgets('a save after midnight goes out for the new day, and the card '
      'says so', (tester) async {
    var now = DateTime.utc(2026, 12, 10, 21, 55);
    server.reply(rulesPath, [const FakeCoreReply.offline()]);

    await withClock(Clock(() => now), () async {
      await pumpEditor(tester);
      await tester.addFreeItem('صلاة للفصل');
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(RuleStartChipsKeys.tomorrow);
      await tester.tapKey(GroupRuleSettingsSheetKeys.done);
      now = DateTime.utc(2026, 12, 11, 22, 5);
      await tester.saveAndConfirm();
    });

    final body = server.requestsTo(rulesPath).single.data as Map;
    expect(body['starts_on'], '2026-12-12');
    expect(
      tester.textOf(GroupRuleSettingsCardKeys.dates),
      'من النهارده، مفتوح',
    );
  });

  testWidgets('«رجوع» on the question sends nothing', (tester) async {
    await withClock(noon, () async {
      await pumpEditor(tester, rule: GroupRule.fromJson(ruleJson));
      await tester.tapKey(RuleSaveBarKeys.save);
      await tester.tapKey(ConfirmationDialogKeys.cancelButton);
    });

    expect(server.requests, isEmpty);
    expect(saved, isEmpty);
  });

  testWidgets('a screen reader is told what stops a save as it appears, on '
      'the page and in the sheet', (tester) async {
    await withClock(noon, () async {
      await pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'ends_on': '2026-12-05'}),
      );
      await tester.tapKey(RuleSaveBarKeys.save);
    });

    expect(
      tester.getSemantics(find.byKey(GroupRuleSettingsCardKeys.error)),
      isSemantics(isLiveRegion: true),
    );
    await tester.tapKey(GroupRuleSettingsCardKeys.change);
    expect(
      tester.getSemantics(find.byKey(GroupRuleSettingsSheetKeys.error)),
      isSemantics(isLiveRegion: true),
    );
  });
}

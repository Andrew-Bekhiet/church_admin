import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/split_verses_fields.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 26, 10));
  const itemKey = 'v_0a0b0c0d';
  const booksPath = '/v1/bible/books';
  const splitPath = '/v1/bible/split';
  const books = FakeCoreReply(200, {
    'items': [
      {'code': 'MAT', 'name': 'إنجيل متى', 'chapters': 28, 'testament': 'nt'},
    ],
  });
  const counted = FakeCoreReply(200, {
    'verse_count': 48,
    'last_day': '2027-01-06',
    'days': <Object>[],
  });
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const heldSplit = <String, Object?>{
    'mode': 'split',
    'book': 'MAT',
    'book_name': 'إنجيل متى',
    'chapter': 5,
    'per_day': 4,
    'start_date': '2026-12-13',
    'remind_at': '07:00',
    'last_day': '2027-01-06',
  };
  const writtenSplit = <String, Object?>{
    'mode': 'split',
    'book': 'MAT',
    'chapter': 5,
    'per_day': 4,
    'start_date': '2026-12-13',
    'remind_at': '07:00',
  };
  FakeCoreReply off(String message) => FakeCoreReply(403, {
    'error': {
      'code': 'feature_disabled',
      'message': message,
      'details': <String, Object?>{},
    },
  });

  Json item(Json verses, {String source = 'personal'}) => {
    'key': itemKey,
    'type': 'check',
    'target': 1,
    'core': false,
    'title': 'إنجيل متى ٥، ٤ آيات في اليوم',
    'verses': verses,
    'source': {'kind': source},
  };

  List<Json> onSundayAndWednesday(Json held) => [
    for (int day = 0; day < 7; day++)
      {
        'weekday': day,
        'items': [if (day == 0 || day == 3) held],
      },
  ];

  Json? versesOn(Object? body, int day) {
    final weekday =
        ((body! as Json)['weekdays'] as List<Object?>)[day]! as Json;
    final items = weekday['items'] as List<Object?>;

    return items.isEmpty ? null : (items.single! as Json)['verses'] as Json?;
  }

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  Future<void> openItem(WidgetTester tester) async {
    await tester.tapKey(RuleEntryTileKeys.tileFor(itemKey));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, Key key, String text) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(key), text);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('a class rule', () {
    late GroupRuleEditorScreenHarness harness;

    setUp(() {
      harness = GroupRuleEditorScreenHarness();
      harness.server
        ..reply(booksPath, [books])
        ..reply(splitPath, [counted]);
    });
    tearDown(defaultTearDown);

    final rule = <String, Object?>{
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
        'weekdays': onSundayAndWednesday(item(heldSplit, source: 'cohort')),
      },
      'next': null,
    };

    Future<void> openEditor(WidgetTester tester) => harness.pumpEditor(
      tester,
      cohort: classCohort,
      offered: const [],
      rule: GroupRule.fromJson(rule),
      questionsOn: true,
      features: const {CoreFeature.ruleVerses},
    );

    testWidgets('a change asks before it is left, and one undone does not', (
      tester,
    ) async {
      await withClock(noon, () async {
        await openEditor(tester);
        await openItem(tester);
        await type(tester, SplitVersesFieldsKeys.perDay, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        await openItem(tester);
        await type(tester, SplitVersesFieldsKeys.perDay, '4');
        await tester.tapKey(RuleVersesSheetKeys.submit);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
      });
    });

    testWidgets('a change asks before it is left', (tester) async {
      await withClock(noon, () async {
        await openEditor(tester);
        await openItem(tester);
        await type(tester, SplitVersesFieldsKeys.perDay, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(
          find.byKey(ConfirmationDialogKeys.confirmButton),
          findsOneWidget,
        );
      });
    });

    testWidgets('a save refused as verses are off names verses, not class '
        'rules', (tester) async {
      harness.server.reply('/v1/cohorts/cohort-1/rules/rule-1', [
        off('Verses are off here'),
      ]);
      await withClock(noon, () async {
        await openEditor(tester);
        await tester.saveAndConfirm();

        expect(
          textOf(tester, RuleSaveBarKeys.error),
          'القانون ما اتحفظش. ممكن الآيات تكون مقفولة في فصل رابعة. '
          'شيل بند الآيات وتقدر تحفظ الباقي.',
        );
      });
    });

    for (final message in [
      'Group rules are off here',
      'Questions are off here',
    ]) {
      testWidgets('a save refused as «$message» does not blame the verses', (
        tester,
      ) async {
        harness.server.reply('/v1/cohorts/cohort-1/rules/rule-1', [
          off(message),
        ]);
        await withClock(noon, () async {
          await openEditor(tester);
          await tester.saveAndConfirm();

          expect(
            textOf(tester, RuleSaveBarKeys.error),
            'الميزة دي لسه مش متاحة',
          );
        });
      });
    }

    testWidgets('a split is still compared with what the Core holds after the '
        'kind changes', (tester) async {
      const path = '/v1/cohorts/cohort-1/rules/rule-1';
      harness.server.reply(path, [const FakeCoreReply.offline()]);
      await withClock(noon, () async {
        await openEditor(tester);
        await openItem(tester);
        await type(tester, SplitVersesFieldsKeys.chapter, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        for (final mode in [GroupRuleMode.replace, GroupRuleMode.add]) {
          await tester.tapKey(GroupRuleSettingsCardKeys.change);
          await tester.tapKey(GroupRuleSettingsSheetKeys.modeFor(mode));
          await tester.tapKey(GroupRuleSettingsSheetKeys.done);
          await tester.pumpAndSettle();
        }
        await openItem(tester);
        await type(tester, SplitVersesFieldsKeys.chapter, '5');
        await type(tester, SplitVersesFieldsKeys.perDay, '6');

        expect(find.byKey(RuleVersesSheetKeys.recounted), findsOneWidget);
        await tester.tapKey(RuleVersesSheetKeys.submit);
        await tester.saveAndConfirm();
      });

      final sent = harness.server
          .requestsTo(path)
          .lastWhere((request) => request.method == 'PUT')
          .data;
      expect(versesOn(sent, 0), {...writtenSplit, 'per_day': 6});
    });
  });
}

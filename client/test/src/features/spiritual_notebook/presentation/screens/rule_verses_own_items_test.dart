import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/own_rule_screen_harness.dart';
import '../../support/own_rule_server.dart';
import '../../support/pump_spiritual_notebook.dart';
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
  const startsAfter =
      'weekday 0: $itemKey: the verses start after the rule, on 2026-12-26';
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
  final tile = find.byKey(RuleEntryTileKeys.tileFor(itemKey));
  final sheet = find.byKey(RuleVersesSheetKeys.submit);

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

  group('his own items', () {
    late OwnRuleScreenHarness harness;

    tearDown(defaultTearDown);

    Future<void> openScreen(
      WidgetTester tester, {
      Set<CoreFeature> features = const {
        CoreFeature.ownRule,
        CoreFeature.ruleVerses,
      },
    }) async {
      harness = OwnRuleScreenHarness()..install(features: features);
      harness.server
        ..reply(OwnRuleReplies.ownRulePath, [
          OwnRuleReplies.ownRule(
            (day) => [
              if (day == 0 || day == 3) item(heldSplit, source: 'own'),
            ],
          ),
        ])
        ..reply(OwnRuleReplies.rulePath, [OwnRuleReplies.rule()])
        ..reply(booksPath, [books])
        ..reply(splitPath, [counted]);
      useTallView(tester);
      await SpiritualNotebookTestApp.pump(
        tester,
        OwnItemsScreen(
          profileId: OwnRuleReplies.profileId,
          itemKey: itemKey,
          onSaved: (_) {},
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
    }

    testWidgets('the item asked for opens, and a change is saved with no '
        'message', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester);
        expect(find.byKey(SplitVersesFieldsKeys.message), findsNothing);
        await type(tester, SplitVersesFieldsKeys.perDay, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      final body = harness.server
          .requestsTo(OwnRuleReplies.ownRulePath)
          .lastWhere((request) => request.method == 'PUT')
          .data;
      expect(versesOn(body, 0), {...writtenSplit, 'per_day': 6});
    });

    testWidgets('the item asked for does not open while verses are off', (
      tester,
    ) async {
      await withClock(noon, () async {
        await openScreen(tester, features: const {CoreFeature.ownRule});
        expect(find.byKey(RuleVersesSheetKeys.close), findsNothing);
        await tester.tapKey(RuleEntryTileKeys.tileFor(itemKey));
      });

      expect(find.byKey(RuleVersesSheetKeys.close), findsNothing);
      expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
    });

    testWidgets('a change stays when his items were changed elsewhere', (
      tester,
    ) async {
      await withClock(noon, () async {
        await openScreen(tester);
        await type(tester, SplitVersesFieldsKeys.perDay, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        harness.server.reply(OwnRuleReplies.ownRulePath, [
          OwnRuleReplies.ownRule(
            (day) => [
              if (day == 0 || day == 3) item(heldSplit, source: 'own'),
              if (day == 1) OwnRuleReplies.visit(),
            ],
          ),
        ]);
        await tester.tapKey(RuleSaveBarKeys.save);
        expect(
          textOf(tester, RuleEntryTileKeys.versesFor(itemKey)),
          '٦ آيات في اليوم',
        );
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      final body = harness.server
          .requestsTo(OwnRuleReplies.ownRulePath)
          .lastWhere((request) => request.method == 'PUT')
          .data;
      expect(versesOn(body, 3), {...writtenSplit, 'per_day': 6});
    });

    testWidgets('a change the Core took, with its answer lost, is known as '
        'his own', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester);
        await type(tester, SplitVersesFieldsKeys.perDay, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        harness.server.saves.add(const FakeCoreReply.offline());
        await tester.tapKey(RuleSaveBarKeys.save);
        harness.server.reply(OwnRuleReplies.ownRulePath, [
          OwnRuleReplies.ownRule(
            (day) => [
              if (day == 0 || day == 3)
                item({
                  ...heldSplit,
                  'per_day': 6,
                  'last_day': '2026-12-30',
                }, source: 'own'),
            ],
          ),
        ]);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      final sent = harness.server
          .requestsTo(OwnRuleReplies.ownRulePath)
          .where((request) => request.method == 'PUT');
      expect(sent, hasLength(2));
      expect(versesOn(sent.last.data, 0), {...writtenSplit, 'per_day': 6});
    });

    testWidgets('a refused save says why with none of the Core’s English', (
      tester,
    ) async {
      await withClock(noon, () async {
        await openScreen(tester);
        await type(tester, SplitVersesFieldsKeys.perDay, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        harness.server.saves.add(
          FakeCoreReply.error(
            422,
            'validation_failed',
            details: {
              'fields': [
                {
                  'field': 'weekdays',
                  'problems': [
                    'weekday 0: $itemKey is not an item of the program',
                  ],
                },
              ],
            },
          ),
        );
        await tester.tapKey(RuleSaveBarKeys.save);

        expect(
          textOf(tester, RuleSaveBarKeys.error),
          'إنجيل متى ٥: ما اتحفظش. ممكن الآيات تكون مقفولة عندك. شيل بند '
          'الآيات وتقدر تحفظ الباقي.',
        );
      });
    });
  });
}

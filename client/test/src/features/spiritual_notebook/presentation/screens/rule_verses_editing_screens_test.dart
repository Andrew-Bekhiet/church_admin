import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/member_rule_screen_harness.dart';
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

  group('a member rule', () {
    late MemberRuleScreenHarness harness;

    setUp(() {
      harness = MemberRuleScreenHarness(
        person: const ResolvedPersonInfo(
          personRef: 'person-1',
          displayName: 'ماركو مينا',
        ),
        cohort: classCohort,
        permissions: const {
          UserPermission.approved,
          UserPermission.readAllData,
          UserPermission.writeAllData,
        },
      );
      harness.server
        ..reply(booksPath, [books])
        ..reply(splitPath, [counted]);
    });
    tearDown(defaultTearDown);

    Json ruleWith(Json verses, {String source = 'personal'}) => {
      'source': 'personal',
      'effective_date': '2026-11-21',
      'full_rule_source': {'kind': 'personal'},
      'offered_items': <Object>[],
      'weekdays': onSundayAndWednesday(item(verses, source: source)),
    };

    Future<void> openScreen(
      WidgetTester tester, {
      Json verses = heldSplit,
      Set<CoreFeature> features = const {CoreFeature.ruleVerses},
      List<FakeCoreReply> saves = const [],
      String source = 'personal',
    }) async {
      final rule = FakeCoreReply(200, ruleWith(verses, source: source));
      harness.server.reply(harness.rulePath, [
        rule,
        if (saves.isEmpty) rule else ...saves,
      ]);
      await harness.pumpScreen(
        tester,
        groupRulesOn: true,
        questionsOn: true,
        features: features,
      );
    }

    Object? savedBody() => harness.server
        .requestsTo(harness.rulePath)
        .lastWhere((request) => request.method == 'PUT')
        .data;

    testWidgets('a split opened and saved as it was writes the same body', (
      tester,
    ) async {
      await withClock(noon, () async {
        await openScreen(tester);
        await openItem(tester);
        await tester.tapKey(RuleVersesSheetKeys.submit);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      expect(versesOn(savedBody(), 0), writtenSplit);
      expect(versesOn(savedBody(), 3), writtenSplit);
      expect(versesOn(savedBody(), 1), isNull);
    });

    testWidgets('a changed number keeps the start, and a changed chapter '
        'starts on the day of the change', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester);
        await openItem(tester);
        await type(tester, SplitVersesFieldsKeys.chapter, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      expect(versesOn(savedBody(), 0), {
        ...writtenSplit,
        'chapter': 6,
        'start_date': '2026-12-26',
      });
    });

    testWidgets('dates opened and saved as they were write the same body', (
      tester,
    ) async {
      Json passage(String date) => {
        'date': date,
        'book': 'MAT',
        'chapter': 5,
        'from_verse': 1,
        'to_verse': 2,
      };
      Json dated(String date, {bool isNamed = false}) => {
        'mode': 'by_day',
        'days': [
          {...passage(date), if (isNamed) 'book_name': 'إنجيل متى'},
        ],
        'remind_at': null,
      };
      final rule = FakeCoreReply(200, {
        'source': 'personal',
        'effective_date': '2026-11-21',
        'full_rule_source': {'kind': 'personal'},
        'offered_items': <Object>[],
        'weekdays': [
          for (int day = 0; day < 7; day++)
            {
              'weekday': day,
              'items': [
                if (day == 0) item(dated('2026-12-20', isNamed: true)),
                if (day == 3) item(dated('2026-12-30', isNamed: true)),
              ],
            },
        ],
      });
      harness.server.reply(harness.rulePath, [rule]);
      await withClock(noon, () async {
        await harness.pumpScreen(
          tester,
          groupRulesOn: true,
          questionsOn: true,
          features: const {CoreFeature.ruleVerses},
        );
        await openItem(tester);
        await tester.tapKey(RuleVersesSheetKeys.submit);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      expect(versesOn(savedBody(), 0), dated('2026-12-20'));
      expect(versesOn(savedBody(), 3), dated('2026-12-30'));
    });

    testWidgets('a split removed and saved leaves the rule', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester);
        await openItem(tester);
        await tester.tapKey(RuleVersesSheetKeys.remove);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      expect(versesOn(savedBody(), 0), isNull);
      expect(versesOn(savedBody(), 3), isNull);
    });

    testWidgets('a refused save says why in words and keeps the change', (
      tester,
    ) async {
      await withClock(noon, () async {
        await openScreen(
          tester,
          saves: [
            FakeCoreReply.error(
              422,
              'validation_failed',
              details: {
                'fields': [
                  {
                    'field': 'weekdays',
                    'problems': [startsAfter],
                  },
                ],
              },
            ),
          ],
        );
        await openItem(tester);
        await type(tester, SplitVersesFieldsKeys.perDay, '6');
        await tester.tapKey(RuleVersesSheetKeys.submit);
        await tester.tapKey(RuleSaveBarKeys.save);

        expect(
          textOf(tester, RuleSaveBarKeys.error),
          'إنجيل متى ٥: الآيات دي بتبدأ بعد أول يوم للتعديل (٢٦ ديسمبر). '
          'غيّر أول يوم، أو شيل البند وضيفه من جديد.',
        );
        expect(
          textOf(tester, RuleEntryTileKeys.versesFor(itemKey)),
          '٦ آيات في اليوم',
        );
      });
    });

    testWidgets('a save refused as his notebook is off does not blame the '
        'verses', (tester) async {
      await withClock(noon, () async {
        await openScreen(
          tester,
          saves: [off('The notebook is off for this person')],
        );
        await tester.tapKey(RuleSaveBarKeys.save);

        expect(
          textOf(tester, RuleSaveBarKeys.error),
          'الميزة دي مش مفعّلة حالياً.',
        );
      });
    });

    testWidgets('an item opens nothing while verses are off, and is written '
        'back as read', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester, features: const {});
        await tester.tapKey(RuleEntryTileKeys.tileFor(itemKey));

        expect(sheet, findsNothing);
        expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      expect(versesOn(savedBody(), 0), writtenSplit);
    });

    testWidgets('an item of a mode this version does not know opens nothing '
        'and is written back unchanged', (tester) async {
      const unknown = <String, Object?>{'mode': 'by_week', 'weeks': 2};
      await withClock(noon, () async {
        await openScreen(tester, verses: unknown);
        await tester.tapKey(RuleEntryTileKeys.tileFor(itemKey));

        expect(sheet, findsNothing);
        expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
        await tester.tapKey(RuleSaveBarKeys.save);
      });

      expect(versesOn(savedBody(), 3), unknown);
    });

    testWidgets('an item a class put there opens nothing', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester, source: 'cohort');

        final locked = find.byKey(RuleLockedItemsKeys.nameFor(itemKey));
        await tester.ensureVisible(locked);
        await tester.pumpAndSettle();
        await tester.tap(locked, warnIfMissed: false);
        await tester.pumpAndSettle();
      });

      expect(sheet, findsNothing);
    });

    testWidgets('a second tap on the tile opens one sheet', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester);
        await tester.ensureVisible(tile);
        await tester.pumpAndSettle();

        await tester.tap(tile);
        await tester.tap(tile, warnIfMissed: false);
        await tester.pumpAndSettle();
      });

      expect(find.byKey(RuleVersesSheetKeys.close), findsOneWidget);
    });
  });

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

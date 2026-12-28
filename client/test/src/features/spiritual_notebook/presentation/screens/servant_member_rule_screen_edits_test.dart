import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../../../utils.dart';
import '../../support/choose_first_level.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_rule_screen_harness.dart';
import '../../support/notebook_contrast.dart';
import '../../support/tap_key.dart';

void main() {
  const effectiveDate = '2026-11-21';
  const ownPrayerKey = 'prayer_prime';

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

  late MemberRuleScreenHarness harness;
  late FakeCoreServer server;
  late String rulePath;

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
    rulePath = harness.rulePath;
  });

  tearDown(defaultTearDown);

  const readingKey = 'r_0000abcd';
  const addedKey = 'jesus_prayer';
  const readingStart = '2026-10-01';
  final rule = FakeCoreReply(200, {
    'source': 'personal',
    'effective_date': effectiveDate,
    'full_rule_source': {'kind': 'personal'},
    'offered_items': [
      {'key': ownPrayerKey, 'type': 'check', 'target': 1},
      {'key': addedKey, 'type': 'count', 'target': 50},
    ],
    'weekdays': [
      for (int day = 0; day < 7; day++)
        {
          'weekday': day,
          'items': [
            {
              'key': ownPrayerKey,
              'type': 'check',
              'target': 1,
              'source': {'kind': 'personal'},
            },
            {
              'key': readingKey,
              'type': 'count',
              'target': 1,
              'reading': {
                'book': 'ACT',
                'from_chapter': 1,
                'to_chapter': 28,
                'start_date': readingStart,
              },
              'source': {'kind': 'personal'},
            },
          ],
        },
    ],
  });

  setUp(() => server.reply(rulePath, [rule]));

  Future<void> removeItem(WidgetTester tester, String key) async {
    await tester.tapKey(RuleEntryTileKeys.tileFor(key));
    await tester.tapKey(RuleItemSheetKeys.remove);
  }

  group('ServantMemberRuleScreen edits', () {
    testWidgets('a reading removed stays listed, and a tap brings it back '
        'from its own first day', (tester) async {
      server.reply(rulePath, [rule, rule]);
      await harness.pumpScreen(tester);
      await removeItem(tester, readingKey);

      await tester.tapKey(RuleEntryTileKeys.tileFor(readingKey));
      await tester.tapKey(RuleItemSheetKeys.done);
      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        server
            .requestsTo(rulePath)
            .where((request) => request.method == 'PUT')
            .single
            .data
            .toString(),
        contains(readingStart),
      );
    });

    testWidgets('the chip of the day picked is shown as chosen', (
      tester,
    ) async {
      await harness.pumpScreen(tester);

      await tester.tapKey(RuleStartChipsKeys.tomorrow);

      expect(
        tester
            .widget<NotebookChoiceChip>(
              find.byKey(RuleStartChipsKeys.tomorrow),
            )
            .isSelected,
        isTrue,
      );
    });

    testWidgets('the program items he does not have reach the add sheet', (
      tester,
    ) async {
      await harness.pumpScreen(tester, groupRulesOn: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.addItem);

      expect(
        tester
            .widget<AddRuleItemSheet>(find.byType(AddRuleItemSheet))
            .programItems
            .map((item) => item.key),
        [addedKey],
      );
    });

    testWidgets('while a save is on its way a tile opens nothing', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(rulePath, [rule, answer.future]);
      await harness.pumpScreen(tester, groupRulesOn: true);
      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();

      await tester.tap(find.byKey(RuleEntryTileKeys.tileFor(ownPrayerKey)));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
      expect(
        tester
            .widget<NotebookChoiceChip>(find.byKey(RuleStartChipsKeys.today))
            .onSelected,
        isNull,
      );
      expect(
        tester
            .widget<RuleAddItemButton>(
              find.byKey(ServantMemberRuleScreenKeys.addItem),
            )
            .onPressed,
        isNull,
      );
      answer.complete(rule);
      await tester.pumpAndSettle();
    });

    testWidgets('while only the level is on its way nothing can be changed or '
        'saved, and the rule shows no progress', (tester) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(harness.levelPath, [answer.future]);
      await harness.pumpScreen(tester, isUnlinked: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.levelButton);
      await tester.chooseFirstLevel();
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byKey(RuleEntryTileKeys.tileFor(ownPrayerKey)));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
      expect(find.byKey(RuleSaveBarKeys.progress), findsNothing);
      expect(
        [
          tester
              .widget<IconButton>(
                find.byKey(ServantMemberRuleScreenKeys.levelButton),
              )
              .onPressed,
          tester
              .widget<FilledButton>(find.byKey(RuleSaveBarKeys.save))
              .onPressed,
        ],
        [null, null],
      );
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('leaving while the rule is on its way says it is being saved', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(rulePath, [rule, answer.future]);
      await harness.pumpScreen(tester);
      await removeItem(tester, readingKey);
      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));

      expect(
        tester
            .widget<ConfirmationDialog>(find.byType(ConfirmationDialog))
            .title,
        'القانون بيتحفظ',
      );
      answer.complete(rule);
      await tester.pumpAndSettle();
    });

    testWidgets('a person whose level is not known gets a level dialog with '
        'nothing chosen', (tester) async {
      await harness.pumpScreen(tester, isUnlinked: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.levelButton);

      expect(
        tester
            .widget<ButtonStyleButton>(
              find.byKey(ServantLevelDialogKeys.saveButton),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('leaving while only the level is on its way asks about the '
        'changes', (tester) async {
      final answer = Completer<FakeCoreReply>();
      server.reply('/v1/people/${person.personRef}/level', [answer.future]);
      await harness.pumpScreen(tester, isUnlinked: true);
      await removeItem(tester, readingKey);
      await tester.tapKey(ServantMemberRuleScreenKeys.levelButton);
      await tester.chooseFirstLevel();
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pump(const Duration(seconds: 1));

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
      expect(
        tester
            .widget<ConfirmationDialog>(find.byType(ConfirmationDialog))
            .title,
        'تسيب التعديلات؟',
      );
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('a rule that fails to save shows no message over the screen', (
      tester,
    ) async {
      server.reply(rulePath, [rule, const FakeCoreReply.offline()]);
      await harness.pumpScreen(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(find.byKey(RuleSaveBarKeys.error), findsOneWidget);
      expect(find.byKey(ServantMemberRuleScreenKeys.outcome), findsNothing);
    });

    testWidgets('a person with a page has no level button here', (
      tester,
    ) async {
      await harness.pumpScreen(tester);

      expect(
        find.byKey(ServantMemberRuleScreenKeys.levelButton),
        findsNothing,
      );
    });

    testWidgets('while his level is saved the screen says so', (tester) async {
      final answer = Completer<FakeCoreReply>();
      server.reply('/v1/people/${person.personRef}/level', [answer.future]);
      await harness.pumpScreen(tester, isUnlinked: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.levelButton);
      await tester.chooseFirstLevel();

      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.byKey(ServantMemberRuleScreenKeys.savingLevel),
        findsOneWidget,
      );
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('a level saved keeps the changes not yet saved', (
      tester,
    ) async {
      server.reply('/v1/people/${person.personRef}/level', [
        const FakeCoreReply(200, {
          'level': 2,
          'part': 1,
          'level_since': '2026-12-09',
        }),
      ]);
      await harness.pumpScreen(tester, isUnlinked: true);
      await removeItem(tester, readingKey);
      await tester.tapKey(ServantMemberRuleScreenKeys.levelButton);
      await tester.chooseFirstLevel();
      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    });

    testWidgets('a refused level says why', (tester) async {
      server.reply('/v1/people/${person.personRef}/level', [
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await harness.pumpScreen(tester, isUnlinked: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.levelButton);
      await tester.chooseFirstLevel();

      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberRuleScreenKeys.outcome))
            .data,
        'ليست لديك صلاحية تعديل القانون والمستوى',
      );
    });

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('«ضيف بند» reads ($theme)', (tester) async {
        await harness.pumpScreen(
          tester,
          groupRulesOn: true,
          theme: NotebookContrast.appTheme(dark: dark),
        );

        final label = find.descendant(
          of: find.byKey(ServantMemberRuleScreenKeys.addItem),
          matching: find.byType(Text),
        );

        expect(
          NotebookContrast.textColorOf(tester, label).contrastAgainst(
            Theme.of(tester.element(label)).scaffoldBackgroundColor,
          ),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
        );
      });
    }

    testWidgets('an item of some days opens on them when removed, and put '
        'back is no change', (tester) async {
      const days = {0, 2, 4, 5};
      final someDays = FakeCoreReply(200, {
        'source': 'personal',
        'offered_items': [
          {'key': addedKey, 'type': 'count', 'target': 50},
        ],
        'weekdays': [
          for (final day in days)
            {
              'weekday': day,
              'items': [
                {
                  'key': addedKey,
                  'type': 'count',
                  'target': day == 5 ? 100 : 50,
                },
              ],
            },
        ],
      });
      server.reply(rulePath, [someDays]);
      await harness.pumpScreen(tester);
      await removeItem(tester, addedKey);

      await tester.tapKey(RuleEntryTileKeys.tileFor(addedKey));

      expect(
        tester.widget<WeekdayChips>(find.byType(WeekdayChips)).days,
        days,
      );
      expect(find.byKey(RuleItemSheetKeys.differsByDay), findsOneWidget);
      await tester.tapKey(RuleItemSheetKeys.done);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    });

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('a draft on the coming rule says so ($theme)', (
        tester,
      ) async {
        await withClock(Clock.fixed(DateTime.utc(2026, 12, 22, 10)), () async {
          const comingFrom = CairoDay(year: 2026, month: 12, day: 23);
          server.reply(rulePath, [
            FakeCoreReply(200, {
              'source': 'personal',
              'upcoming': {
                'source': 'personal',
                'effective_date': comingFrom.wire,
              },
            }),
          ]);
          await harness.pumpScreen(
            tester,
            theme: NotebookContrast.appTheme(dark: dark),
          );
          final line = find.byKey(ServantMemberRuleScreenKeys.comingRule);
          expect(line, findsNothing);

          await tester.tapKey(RuleStartChipsKeys.tomorrow);

          expect(
            tester.widget<Text>(line).data,
            'التعديل ده على القانون اللي بيبدأ من ${comingFrom.dayAndMonth}',
          );
          expect(
            NotebookContrast.textColorOf(tester, line).contrastAgainst(
              Theme.of(tester.element(line)).scaffoldBackgroundColor,
            ),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          );
          expect(tester.getSemantics(line), isSemantics(isLiveRegion: true));
        });
      });
    }
  });
}

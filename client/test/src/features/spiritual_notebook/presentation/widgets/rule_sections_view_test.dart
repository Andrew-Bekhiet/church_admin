import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/digit_dots.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const classRule = ItemSource(
    kind: RuleSource.cohort,
    cohortId: 'cohort-1',
    cohortName: 'رابعة',
    ruleId: 'rule-1',
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const terce = RuleItem(
    key: 'prayer_terce',
    type: CoreItemType.check,
    target: 1,
    core: false,
  );
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
    source: classRule,
  );
  const unknown = RuleItem(
    key: 'zz_new_kind',
    type: CoreItemType.check,
    target: 1,
    core: false,
  );
  const question = RuleItem(
    key: 'q_00000001',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'إيه أكتر آية أثّرت فيك النهارده؟',
    source: classRule,
  );
  const reading = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 1,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 1,
      toChapter: 28,
    ),
  );
  final week = RuleWeek.of([
    const RuleWeekday(
      weekday: 0,
      items: [prime, jesusPrayer, unknown, question],
    ),
    RuleWeekday(
      weekday: 1,
      items: [
        prime,
        jesusPrayer.copyWith(target: 100, ownTarget: 50, raisedBy: classRule),
      ],
    ),
  ]);

  Future<void> pump(
    WidgetTester tester, {
    List<RuleItem> offered = const [],
    ValueChanged<RuleEntry>? onTap,
    List<RuleEntry>? entries,
  }) {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: RuleSectionsView(
          entries: entries ?? week.entriesWith(offered),
          knownCohorts: const [classCohort],
          onTap: onTap,
        ),
      ),
    );
  }

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  List<String?> tagsUnder(WidgetTester tester, Key key) => [
    for (final label in tester.widgetList<Text>(
      find.descendant(
        of: find.byKey(key),
        matching: find.byKey(SpiritualNotebookTagKeys.label),
      ),
    ))
      label.data,
  ];

  group('RuleSectionsView', () {
    testWidgets('each item is drawn once, whatever its kind', (tester) async {
      await pump(tester);

      for (final item in [prime, jesusPrayer, unknown]) {
        expect(find.byKey(RuleEntryTileKeys.tileFor(item.key)), findsOneWidget);
      }
      expect(
        find.byKey(RuleQuestionCardKeys.selfFor(question.key)),
        findsOneWidget,
      );
    });

    testWidgets('an item says the days it is on', (tester) async {
      await pump(tester);

      expect(
        textOf(tester, RuleEntryTileKeys.daysFor(prime.key)),
        'أحد، اتنين',
      );
    });

    testWidgets('a tile has a tag for each rule its item comes from', (
      tester,
    ) async {
      final week = RuleWeek.of([
        const RuleWeekday(weekday: 0, items: [jesusPrayer]),
        RuleWeekday(
          weekday: 5,
          items: [
            jesusPrayer.copyWith(
              source: const ItemSource(
                kind: RuleSource.cohort,
                cohortId: 'cohort-2',
                cohortName: 'ثانوي',
                ruleId: 'rule-2',
              ),
            ),
          ],
        ),
      ]);

      await pump(tester, entries: week.entries);

      expect(tagsUnder(tester, RuleEntryTileKeys.tileFor(jesusPrayer.key)), [
        'من قانون الفصل: أحد',
        'من قانون ثانوي: جمعة',
      ]);
    });

    for (final (name, target, words) in const [
      ('one chapter a day', 1, 'من إصحاح ١ لحد ٢٨، إصحاح في اليوم'),
      ('3 chapters a day', 3, 'من إصحاح ١ لحد ٢٨، ٣ إصحاحات في اليوم'),
    ]) {
      testWidgets('a reading of $name says so beside its chapters', (
        tester,
      ) async {
        final week = RuleWeek.of([
          RuleWeekday(weekday: 0, items: [reading.copyWith(target: target)]),
        ]);

        await pump(tester, entries: week.entries);

        expect(
          textOf(tester, RuleEntryTileKeys.readingFor(reading.key)),
          words,
        );
      });
    }

    for (final (name, day, words) in const [
      ('names no one number over the week', null, 'إصحاحات في اليوم'),
      ('names the number of the day picked', 1, '٣ إصحاحات في اليوم'),
    ]) {
      testWidgets('a reading whose chapters a day differ $name', (
        tester,
      ) async {
        final week = RuleWeek.of([
          const RuleWeekday(weekday: 0, items: [reading]),
          RuleWeekday(weekday: 1, items: [reading.copyWith(target: 3)]),
        ]);

        await pump(tester, entries: week.entriesOn(day));

        expect(
          textOf(tester, RuleEntryTileKeys.readingFor(reading.key)),
          'من إصحاح ١ لحد ٢٨، $words',
        );
      });
    }

    testWidgets('a reading says the chapters a day of the day picked', (
      tester,
    ) async {
      final week = RuleWeek.of([
        const RuleWeekday(weekday: 0, items: [reading]),
        RuleWeekday(weekday: 1, items: [reading.copyWith(target: 3)]),
      ]);

      await pump(tester, entries: week.entries, weekday: 1);

      expect(
        textOf(tester, RuleEntryTileKeys.readingFor(reading.key)),
        'من إصحاح ١ لحد ٢٨، ٣ إصحاحات في اليوم',
      );
    });

    testWidgets('a question of the week is tagged with its days and rule', (
      tester,
    ) async {
      await pump(tester);

      expect(
        tagsUnder(tester, RuleQuestionCardKeys.selfFor(question.key)),
        ['أحد', 'من قانون الفصل'],
      );
    });

    testWidgets('a question of one day is not tagged with its days', (
      tester,
    ) async {
      await pump(tester, entries: week.entriesOn(0));

      expect(
        tagsUnder(tester, RuleQuestionCardKeys.selfFor(question.key)),
        ['من قانون الفصل'],
      );
    });

    testWidgets('a tile says each raise of its item', (tester) async {
      final raised = jesusPrayer.copyWith(
        target: 100,
        ownTarget: 50,
        raisedBy: classRule,
      );
      final week = RuleWeek.of([
        RuleWeekday(weekday: 5, items: [raised]),
        RuleWeekday(weekday: 6, items: [raised.copyWith(target: 150)]),
      ]);

      await pump(tester, entries: week.entries);

      expect(
        [
          for (final raise in [0, 1])
            textOf(tester, RuleEntryTileKeys.raisedFor(jesusPrayer.key, raise)),
        ],
        [
          'زوّده قانون فصل رابعة لـ ١٠٠: جمعة',
          'زوّده قانون فصل رابعة لـ ١٥٠: سبت',
        ],
      );
    });

    testWidgets('an item not in the rule can be tapped to add it', (
      tester,
    ) async {
      RuleEntry? tapped;
      await pump(
        tester,
        offered: const [prime, terce],
        onTap: (entry) => tapped = entry,
      );

      await tester.tap(find.byKey(RuleEntryTileKeys.tileFor(terce.key)));

      expect(tapped, const OfferedRuleEntry(terce));
    });

    testWidgets('a tapped question card hands back its entry', (tester) async {
      RuleEntry? tapped;
      await pump(tester, onTap: (entry) => tapped = entry);

      await tester.tap(find.byKey(RuleQuestionCardKeys.selfFor(question.key)));

      expect(tapped?.item, question);
    });

    testWidgets('a part with nothing in it is left out', (tester) async {
      await pump(tester, entries: const [OfferedRuleEntry(prime)]);

      expect(
        find.byKey(
          RuleSectionsViewKeys.sectionFor(RuleItemSection.questions),
        ),
        findsNothing,
      );
    });

    testWidgets('a screen reader hears that an item is in the rule', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pump(tester, offered: const [prime, terce], onTap: (_) {});

      expect(
        tester.getSemantics(find.byKey(RuleEntryTileKeys.tileFor(prime.key))),
        isSemantics(value: 'في القانون', isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('a screen reader hears that an item is not in the rule', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pump(tester, offered: const [prime, terce], onTap: (_) {});

      expect(
        tester.getSemantics(find.byKey(RuleEntryTileKeys.tileFor(terce.key))),
        isSemantics(value: 'مش في القانون'),
      );
      semantics.dispose();
    });

    testWidgets('a tile of a rule that is read is heard by its name alone', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: RuleSectionsView.read(entries: week.entries),
        ),
      );

      expect(
        tester.getSemantics(find.byKey(RuleEntryTileKeys.tileFor(prime.key))),
        isSemantics(value: '', isButton: false, hasTapAction: false),
      );
      semantics.dispose();
    });

    testWidgets('a tile that waits for a save still says it is in the rule', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pump(tester);

      expect(
        tester.getSemantics(find.byKey(RuleEntryTileKeys.tileFor(prime.key))),
        isSemantics(value: 'في القانون', hasTapAction: false),
      );
      semantics.dispose();
    });

    testWidgets('a question card that can be tapped is heard as a button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pump(tester, onTap: (_) {});

      expect(
        tester.getSemantics(
          find.byKey(RuleQuestionCardKeys.textFor(question.key)),
        ),
        isSemantics(isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('a question card that is read is not heard as a button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pump(tester);

      expect(
        tester.getSemantics(
          find.byKey(RuleQuestionCardKeys.textFor(question.key)),
        ),
        isSemantics(isButton: false, hasTapAction: false),
      );
      semantics.dispose();
    });

    testWidgets('no «·» touches a digit', (tester) async {
      await pump(tester);

      expect(
        DigitDots.textsUnder(tester, find.byKey(RuleSectionsViewKeys.self)),
        isEmpty,
      );
    });
  });
}

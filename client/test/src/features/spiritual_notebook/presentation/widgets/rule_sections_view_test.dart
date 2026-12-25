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
    int? weekday,
    List<RuleItem> offered = const [],
    ValueChanged<RuleEntry>? onTap,
    Widget? questionsAction,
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
          weekday: weekday,
          knownCohorts: const [classCohort],
          onTap: onTap,
          questionsAction: questionsAction,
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
        matching: find.byKey(RuleTagKeys.label),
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

    testWidgets('an item of a kind the app does not know has a name', (
      tester,
    ) async {
      await pump(tester);

      expect(
        textOf(tester, RuleEntryTileKeys.nameFor(unknown.key)),
        'بند في قانونك',
      );
    });

    testWidgets('an item says the days it is on', (tester) async {
      await pump(tester);

      expect(
        textOf(tester, RuleEntryTileKeys.daysFor(prime.key)),
        'أحد، اتنين',
      );
    });

    testWidgets('one day shows that day alone, at its target', (tester) async {
      await pump(tester, weekday: 1);

      expect(find.byKey(RuleEntryTileKeys.tileFor(unknown.key)), findsNothing);
      expect(find.byKey(RuleEntryTileKeys.daysFor(prime.key)), findsNothing);
      expect(
        textOf(tester, RuleEntryTileKeys.numberFor(jesusPrayer.key)),
        '١٠٠',
      );
    });

    testWidgets('an item of a class rule is tagged with it', (tester) async {
      await pump(tester);

      expect(
        tester
            .widget<RuleTag>(
              find.byKey(RuleEntryTileKeys.tagFor(jesusPrayer.key)),
            )
            .label,
        'من قانون الفصل',
      );
    });

    testWidgets('a day is tagged with where the item of that day came from', (
      tester,
    ) async {
      final week = RuleWeek.of([
        const RuleWeekday(weekday: 0, items: [jesusPrayer]),
        RuleWeekday(
          weekday: 1,
          items: [
            jesusPrayer.copyWith(
              source: const ItemSource(kind: RuleSource.program),
            ),
          ],
        ),
      ]);

      await pump(tester, entries: week.entries, weekday: 1);

      expect(tagsUnder(tester, RuleEntryTileKeys.tileFor(jesusPrayer.key)), [
        'قانون المرحلة',
      ]);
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
      await pump(tester, weekday: 0);

      expect(
        tagsUnder(tester, RuleQuestionCardKeys.selfFor(question.key)),
        ['من قانون الفصل'],
      );
    });

    testWidgets('a raised target says which rule raised it', (tester) async {
      await pump(tester, weekday: 1);

      expect(
        textOf(tester, RuleEntryTileKeys.raisedFor(jesusPrayer.key)),
        'زوّده قانون فصل رابعة لـ ١٠٠',
      );
    });

    testWidgets('a day without the raise does not say there is one', (
      tester,
    ) async {
      await pump(tester, weekday: 0);

      expect(
        find.byKey(RuleEntryTileKeys.raisedFor(jesusPrayer.key)),
        findsNothing,
      );
    });

    testWidgets('the week says the raise of the day that has one', (
      tester,
    ) async {
      await pump(tester);

      expect(
        textOf(tester, RuleEntryTileKeys.raisedFor(jesusPrayer.key)),
        'زوّده قانون فصل رابعة لـ ١٠٠',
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

      expect(tapped, const RuleEntry(item: terce));
    });

    testWidgets('a tapped question card hands back its entry', (tester) async {
      RuleEntry? tapped;
      await pump(tester, onTap: (entry) => tapped = entry);

      await tester.tap(find.byKey(RuleQuestionCardKeys.selfFor(question.key)));

      expect(tapped?.item, question);
    });

    testWidgets('the questions action stays when there is no question', (
      tester,
    ) async {
      const actionKey = Key('questions action');

      await pump(
        tester,
        entries: const [],
        questionsAction: const SizedBox(key: actionKey, width: 1, height: 1),
      );

      expect(find.byKey(actionKey), findsOneWidget);
    });

    testWidgets('a part with nothing in it is left out', (tester) async {
      await pump(tester, entries: const [RuleEntry(item: prime)]);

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

    testWidgets('a tile of a rule that is read cannot be tapped', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pump(tester);

      expect(
        tester.getSemantics(find.byKey(RuleEntryTileKeys.tileFor(prime.key))),
        isSemantics(isButton: false, hasTapAction: false),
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

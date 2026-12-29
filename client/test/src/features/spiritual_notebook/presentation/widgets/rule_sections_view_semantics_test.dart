import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  group('RuleSectionsView, to a screen reader', () {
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
          child: RuleSectionsView.readOnly(entries: week.entries),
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

    for (final (name, entry, words) in [
      ('in the rule', week.entries.last, 'في القانون'),
      ('not in the rule', const OfferedRuleEntry(question), 'مش في القانون'),
    ]) {
      testWidgets('a screen reader hears that a question is $name', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();

        await pump(tester, entries: [entry], onTap: (_) {});

        expect(
          tester.getSemantics(
            find.byKey(RuleQuestionCardKeys.textFor(question.key)),
          ),
          isSemantics(value: words),
        );
        semantics.dispose();
      });
    }
  });
}

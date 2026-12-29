import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_edits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const asked = RuleQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.shared,
    countsInPoints: true,
  );
  const reworded = RuleQuestion(
    text: 'إيه اللي فرّحك؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.private,
    countsInPoints: false,
  );
  const item = RuleItem(
    key: 'q_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'موقف حسّيت فيه بربنا؟',
    question: asked,
  );
  final saved = RuleWeek.of(const [
    RuleWeekday(weekday: 0, items: [item]),
  ]);
  final empty = RuleWeek.of(const []);

  Map<CoreWeekday, RuleQuestion?> askedByDay(RuleEdits edits, RuleWeek week) =>
      {
        ...?edits
            .applyTo(week)
            .itemWith(item.key)
            ?.itemByDay
            .map((day, held) => MapEntry(day, held.question)),
      };

  group('Edits of a question', () {
    test('new days keep the new question', () {
      final edits = const RuleEdits()
          .withEdit(
            const SetRuleQuestion(item, reworded, {CoreWeekday.sunday}),
            savedWeek: saved,
          )
          .withEdit(
            const SetRuleItem(item, {
              CoreWeekday.tuesday,
              CoreWeekday.wednesday,
            }),
            savedWeek: saved,
          );

      expect(askedByDay(edits, saved), {
        CoreWeekday.tuesday: reworded,
        CoreWeekday.wednesday: reworded,
      });
    });

    test('a new question after new days keeps both', () {
      final edits = const RuleEdits()
          .withEdit(
            const SetRuleItem(item, {
              CoreWeekday.tuesday,
              CoreWeekday.wednesday,
            }),
            savedWeek: saved,
          )
          .withEdit(
            const SetRuleQuestion(item, reworded, {
              CoreWeekday.tuesday,
              CoreWeekday.wednesday,
            }),
            savedWeek: saved,
          );

      expect(askedByDay(edits, saved), {
        CoreWeekday.tuesday: reworded,
        CoreWeekday.wednesday: reworded,
      });
    });

    test('new days of a question not yet saved keep it', () {
      final bare = RuleItem(
        key: item.key,
        type: CoreItemType.check,
        target: 1,
        core: false,
      );

      final edits = const RuleEdits()
          .withEdit(
            SetRuleQuestion(bare, asked, const {CoreWeekday.sunday}),
            savedWeek: empty,
          )
          .withEdit(
            SetRuleItem(bare, const {CoreWeekday.thursday}),
            savedWeek: empty,
          );

      expect(askedByDay(edits, empty), {CoreWeekday.thursday: asked});
    });

    test('new days over a coming rule keep its own wording on every day', () {
      final coming = RuleWeek.of([
        RuleWeekday(
          weekday: 0,
          items: [
            item.copyWith(question: reworded, title: reworded.text),
          ],
        ),
      ]);

      final edits = const RuleEdits().withEdit(
        const SetRuleItem(item, {CoreWeekday.sunday, CoreWeekday.monday}),
        savedWeek: saved,
      );

      expect(askedByDay(edits, coming), {
        CoreWeekday.sunday: reworded,
        CoreWeekday.monday: reworded,
      });
      expect(
        edits
            .applyTo(coming)
            .itemWith(item.key)
            ?.itemByDay[CoreWeekday.monday]
            ?.title,
        'إيه اللي فرّحك؟',
      );
      expect(askedByDay(edits, saved), {
        CoreWeekday.sunday: asked,
        CoreWeekday.monday: asked,
      });
    });

    test('two edits that ask differently are not the same', () {
      expect(
        const SetRuleQuestion(item, asked, {CoreWeekday.sunday}),
        isNot(const SetRuleQuestion(item, reworded, {CoreWeekday.sunday})),
      );
    });

    test('a question taken out and put back is no change', () {
      final edits = const RuleEdits()
          .withEdit(const RemoveRuleItem(item), savedWeek: saved)
          .withEdit(
            const SetRuleItem(item, {CoreWeekday.sunday}),
            savedWeek: saved,
          );

      expect(edits, const RuleEdits());
    });

    test('the same question on the same days is no change', () {
      final edits = const RuleEdits().withEdit(
        const SetRuleQuestion(item, asked, {CoreWeekday.sunday}),
        savedWeek: saved,
      );

      expect(edits, const RuleEdits());
    });
  });
}

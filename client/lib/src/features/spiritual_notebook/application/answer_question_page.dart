import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// What the answer screen shows, whatever the save is doing.
class AnswerQuestionPage extends Equatable {
  final QuestionToAnswer question;
  final AnswerDraft draft;

  /// The saved answer the words are being written over.
  final AnswerDraft? base;

  /// The question and reader the words are being written under.
  final SeenQuestion seen;

  /// A saved answer that the draft was not written over.
  final DayAnswer? newerAnswer;

  bool get hasUnsavedWords =>
      draft.keptText.isNotEmpty && !draft.isHeldAs(question.answer);

  StoredAnswerDraft get stored =>
      StoredAnswerDraft(draft: draft, seen: seen, base: base);

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [question, draft, base, seen, newerAnswer];

  const AnswerQuestionPage({
    required this.question,
    required this.draft,
    required this.seen,
    this.base,
    this.newerAnswer,
  });

  factory AnswerQuestionPage.opening(QuestionToAnswer question) {
    final saved = switch (question.answer) {
      final answer? => AnswerDraft.of(answer),
      null => null,
    };

    return AnswerQuestionPage(
      question: question,
      draft: saved ?? AnswerDraft.empty,
      base: saved,
      seen: question.seen,
    );
  }

  AnswerQuestionPage copyWith({
    QuestionToAnswer? question,
    AnswerDraft? draft,
    SeenQuestion? seen,
    DayAnswer? newerAnswer,
  }) => AnswerQuestionPage(
    question: question ?? this.question,
    draft: draft ?? this.draft,
    base: base,
    seen: seen ?? this.seen,
    newerAnswer: newerAnswer ?? this.newerAnswer,
  );

  /// The page once the Core holds the draft as [question]'s answer.
  AnswerQuestionPage savedAs(QuestionToAnswer question) => AnswerQuestionPage(
    question: question,
    draft: draft,
    base: switch (question.answer) {
      final answer? => AnswerDraft.of(answer),
      null => base,
    },
    seen: seen,
  );

  /// Ready to be written on, unless its day is closed.
  AnswerQuestionState opened() => question.isEditable
      ? AnswerQuestionEditing(this)
      : AnswerQuestionDayClosed(this);

  /// With the words the phone kept in [kept].
  AnswerQuestionState restored(StoredAnswerDraft kept) {
    final page = AnswerQuestionPage(
      question: question,
      draft: kept.draft,
      base: kept.base,
      seen: kept.seen,
      newerAnswer: kept.base != base ? question.answer : null,
    );
    if (!question.isEditable) return AnswerQuestionDayClosed(page);

    return kept.seen != question.seen
        ? AnswerQuestionChanged(page)
        : AnswerQuestionRestored(page);
  }

  DayItem? itemIn(DayView day) =>
      day.items.firstWhereOrNull((item) => item.key == question.itemKey);

  /// What [day], the Core's reply to a save, says became of the words.
  AnswerQuestionState afterSaving(DayView day) {
    final item = itemIn(day);
    if (item == null) return AnswerQuestionNotHeld(this);
    final shown = QuestionToAnswer.of(day, item);
    if (item.answer case final answer? when draft.isHeldAs(answer)) {
      return AnswerQuestionSaved(savedAs(shown), day);
    }

    // The Core holds other words: shown before a save can replace them.
    final page = copyWith(
      question: item.question == null ? null : shown,
      newerAnswer: _newerIn(item),
    );
    if (!day.editable) return AnswerQuestionDayClosed(page);

    return page.question.seen == question.seen
        ? AnswerQuestionNotHeld(page)
        : AnswerQuestionChanged(page);
  }

  /// What [day], read after [refusal], says of why the words were refused.
  AnswerQuestionState afterRefusal(DayView day, CoreApiException refusal) {
    if (!day.editable) return AnswerQuestionDayClosed(this);
    final item = itemIn(day);
    if (item == null || item.question == null) return AnswerQuestionGone(this);
    if (refusal is! CoreConflictException) {
      return AnswerQuestionSaveFailed(this, refusal);
    }
    final fresh = QuestionToAnswer.of(day, item);
    final page = copyWith(question: fresh, newerAnswer: _newerIn(item));

    // Nothing he saw changed: the op_id was spent, and the next try has one.
    return fresh.seen == question.seen
        ? AnswerQuestionSaveFailed(page, refusal)
        : AnswerQuestionChanged(page);
  }

  // The answer of [item] the words were not written over, if it has one.
  DayAnswer? _newerIn(DayItem item) => switch (item.answer) {
    final answer? when AnswerDraft.of(answer) != base => answer,
    _ => null,
  };
}

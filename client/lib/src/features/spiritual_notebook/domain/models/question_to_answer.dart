import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:equatable/equatable.dart';

/// One question of one day, as the screen that answers it takes it.
class QuestionToAnswer extends Equatable {
  final String day;
  final String itemKey;
  final SeenQuestion seen;
  final AnswerKind answerKind;
  final DayAnswer? answer;
  final ItemSource? source;

  final bool isEditable;

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [
    day,
    itemKey,
    seen,
    answerKind,
    answer,
    source,
    isEditable,
  ];

  const QuestionToAnswer({
    required this.day,
    required this.itemKey,
    required this.seen,
    required this.answerKind,
    required this.isEditable,
    this.answer,
    this.source,
  });

  QuestionToAnswer.of(DayView day, DayItem item)
    : this(
        isEditable: day.editable,
        day: day.day,
        itemKey: item.key,
        seen: SeenQuestion.of(item),
        answerKind: item.question?.answerKind ?? AnswerKind.text,
        answer: item.answer,
        source: item.source,
      );
}

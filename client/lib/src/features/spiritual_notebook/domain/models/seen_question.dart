import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// What the servant saw over his answer: the Core refuses the write when
/// either has changed since.
class SeenQuestion extends Equatable {
  final String text;
  final AnswerVisibility visibility;

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [text, visibility];

  const SeenQuestion({required this.text, required this.visibility});

  SeenQuestion.of(DayItem item)
    : this(text: item.seenQuestion, visibility: item.seenVisibility);
}

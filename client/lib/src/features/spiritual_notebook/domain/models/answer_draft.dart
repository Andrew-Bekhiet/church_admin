import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class AnswerDraft extends Equatable {
  static const AnswerDraft empty = AnswerDraft(text: '');

  final String text;
  final AnswerVerse? verse;

  String get keptText => text.asCoreKeeps;

  bool get isValid => text.fitsCoreLength(DayAnswer.maxTextLength);

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [text, verse];

  const AnswerDraft({required this.text, this.verse});

  AnswerDraft.of(DayAnswer answer)
    : this(text: answer.text, verse: answer.verse);

  /// Whether [answer], as the Core sent it back, holds these words and this
  /// verse: a write the Core had already taken answers 200 with the old ones.
  bool isHeldAs(DayAnswer? answer) =>
      answer != null &&
      answer.text == keptText &&
      const MapEquality<String, dynamic>().equals(
        answer.verse?.toWriteJson(),
        verse?.toWriteJson(),
      );
}

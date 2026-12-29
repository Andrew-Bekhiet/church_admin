import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'answer_draft.freezed.dart';
part 'answer_draft.g.dart';

/// Without `toString`, so an answer's words never reach a log.
@Freezed(copyWith: false, toStringOverride: false)
@coreFromAndToJson
class AnswerDraft with _$AnswerDraft {
  static const AnswerDraft empty = AnswerDraft(text: '');

  static Map<String, dynamic>? _verseJson(AnswerVerse? verse) => verse == null
      ? null
      : {...verse.toWriteJson(), 'book_name': verse.bookName};

  @JsonKey(defaultValue: '')
  final String text;

  @JsonKey(readValue: CoreJson.objectOrNull, toJson: _verseJson)
  final AnswerVerse? verse;

  String get keptText => text.asCoreKeeps;

  bool get isValid => text.fitsCoreLength(DayAnswer.maxTextLength);

  const AnswerDraft({required this.text, this.verse});

  AnswerDraft.of(DayAnswer answer)
    : this(text: answer.text, verse: answer.verse);

  factory AnswerDraft.fromJson(Json json) => _$AnswerDraftFromJson(json);

  /// Whether [answer], as the Core sent it back, holds these words and this
  /// verse: a write the Core had already taken answers 200 with the old ones.
  bool isHeldAs(DayAnswer? answer) =>
      answer != null &&
      answer.text == keptText &&
      const MapEquality<String, dynamic>().equals(
        answer.verse?.toWriteJson(),
        verse?.toWriteJson(),
      );

  /// Whether it says something [answer] does not. Without text it says nothing
  /// over a saved one: kept, it would come back as that answer emptied.
  bool isWorthKeepingOver(DayAnswer? answer) =>
      !isHeldAs(answer) &&
      (keptText.isNotEmpty || answer == null && this != empty);

  Json toJson() => _$AnswerDraftToJson(this);
}

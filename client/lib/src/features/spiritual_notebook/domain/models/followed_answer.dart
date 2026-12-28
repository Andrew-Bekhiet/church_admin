import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'followed_answer.freezed.dart';
part 'followed_answer.g.dart';

@Freezed(copyWith: false, toStringOverride: false)
@coreFromJson
class FollowedAnswer with _$FollowedAnswer {
  /// Empty in one person's list.
  @JsonKey(defaultValue: '')
  final String personRef;

  /// Only for a person Church Admin does not hold.
  final String? displayName;

  @JsonKey(defaultValue: '')
  final String day;

  @JsonKey(defaultValue: '')
  final String itemKey;

  @JsonKey(defaultValue: '')
  final String questionText;

  @JsonKey(name: 'shared', defaultValue: false)
  final bool isShared;

  /// None when its words are not shown to this reader.
  final String? text;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final AnswerVerse? verse;

  const FollowedAnswer({
    required this.personRef,
    required this.day,
    required this.itemKey,
    required this.questionText,
    required this.isShared,
    this.displayName,
    this.text,
    this.verse,
  });

  factory FollowedAnswer.fromJson(Json json) => _$FollowedAnswerFromJson(json);
}

import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'followed_answer.freezed.dart';
part 'followed_answer.g.dart';

@Freezed(copyWith: false, toStringOverride: false)
@coreFromJson
class FollowedAnswer with _$FollowedAnswer {
  // Words the Core does not mark as shared never enter the app, whatever it
  // sends with them.
  static Object? _sharedText(Map<dynamic, dynamic> json, String key) =>
      json['shared'] == true ? json[key] : null;

  static Object? _sharedVerse(Map<dynamic, dynamic> json, String key) =>
      json['shared'] == true ? CoreJson.objectOrNull(json, key) : null;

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
  @JsonKey(readValue: _sharedText)
  final String? text;

  @JsonKey(readValue: _sharedVerse)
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

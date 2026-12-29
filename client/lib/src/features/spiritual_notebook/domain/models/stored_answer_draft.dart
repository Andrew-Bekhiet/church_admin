import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'stored_answer_draft.freezed.dart';
part 'stored_answer_draft.g.dart';

/// An unsaved answer as the phone keeps it.
@Freezed(copyWith: false, toStringOverride: false)
@coreFromAndToJson
class StoredAnswerDraft with _$StoredAnswerDraft {
  // One that cannot be read matches no question, so he is told and his words
  // are kept.
  static Object _objectOrEmpty(Map<dynamic, dynamic> json, String key) =>
      CoreJson.objectOrNull(json, key) ?? <String, dynamic>{};

  final AnswerDraft draft;

  /// The saved answer it was written over, to tell a newer one apart.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final AnswerDraft? base;

  /// The question and the reader he wrote them under.
  @JsonKey(readValue: _objectOrEmpty)
  final SeenQuestion seen;

  const StoredAnswerDraft({
    required this.draft,
    required this.seen,
    this.base,
  });

  factory StoredAnswerDraft.fromJson(Json json) =>
      _$StoredAnswerDraftFromJson(json);

  Json toJson() => _$StoredAnswerDraftToJson(this);
}

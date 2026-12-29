import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'answer_counts.freezed.dart';
part 'answer_counts.g.dart';

@coreModel
@coreFromJson
class AnswerCounts with _$AnswerCounts {
  @JsonKey(defaultValue: 0)
  final int answered;

  @JsonKey(defaultValue: 0)
  final int shared;

  @JsonKey(defaultValue: 0)
  final int notYet;

  const AnswerCounts({
    required this.answered,
    required this.shared,
    required this.notYet,
  });

  factory AnswerCounts.fromJson(Json json) => _$AnswerCountsFromJson(json);
}

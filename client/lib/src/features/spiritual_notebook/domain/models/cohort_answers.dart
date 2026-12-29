import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cohort_answers.freezed.dart';
part 'cohort_answers.g.dart';

@coreModel
@coreFromJson
class CohortAnswers with _$CohortAnswers {
  @JsonKey(readValue: CoreJson.object)
  final CohortQuestion question;

  @JsonKey(defaultValue: '')
  final String day;

  @JsonKey(readValue: CoreJson.object)
  final AnswerCounts counts;

  /// Who answered, the shared answers first.
  @JsonKey(readValue: CoreJson.objects, defaultValue: <FollowedAnswer>[])
  final List<FollowedAnswer> items;

  const CohortAnswers({
    required this.question,
    required this.day,
    required this.counts,
    required this.items,
  });

  factory CohortAnswers.fromJson(Json json) => _$CohortAnswersFromJson(json);
}

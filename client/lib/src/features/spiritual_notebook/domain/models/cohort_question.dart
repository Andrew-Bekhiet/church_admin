import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cohort_question.freezed.dart';
part 'cohort_question.g.dart';

@coreModel
@coreFromJson
class CohortQuestion with _$CohortQuestion {
  static Set<CoreWeekday> _weekdaysFromJson(List<dynamic>? numbers) => {
    for (final number in numbers ?? const <dynamic>[])
      ?CoreWeekday.tryParse((number as num).toInt()),
  };

  @JsonKey(defaultValue: '')
  final String key;

  @JsonKey(readValue: CoreJson.object)
  final RuleQuestion question;

  @JsonKey(fromJson: _weekdaysFromJson)
  final Set<CoreWeekday> weekdays;

  @JsonKey(defaultValue: '')
  final String ruleId;

  @JsonKey(defaultValue: '')
  final String cohortName;

  const CohortQuestion({
    required this.key,
    required this.question,
    required this.weekdays,
    required this.ruleId,
    required this.cohortName,
  });

  factory CohortQuestion.fromJson(Json json) => _$CohortQuestionFromJson(json);
}

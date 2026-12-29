import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'encouragement_result.freezed.dart';
part 'encouragement_result.g.dart';

@coreModel
@coreFromJson
class EncouragementResult with _$EncouragementResult {
  // The reason for each person at [key] that was skipped; one sent without
  // a person or a reason is left out.
  static Object? _skippedReasons(Map<dynamic, dynamic> json, String key) => {
    for (final skipped in CoreJson.objects(json, key) ?? const [])
      if (skipped case {
        'person_ref': final String personRef,
        'reason': final String reason,
      })
        personRef: reason,
  };

  /// The people who were encouraged.
  @JsonKey(readValue: CoreJson.list, defaultValue: <String>[])
  final List<String> sent;

  @JsonKey(
    name: 'skipped',
    readValue: _skippedReasons,
    defaultValue: <String, String>{},
  )
  final Map<String, String> skippedReasons;

  const EncouragementResult({
    required this.sent,
    required this.skippedReasons,
  });

  factory EncouragementResult.fromJson(Json json) =>
      _$EncouragementResultFromJson(json);
}

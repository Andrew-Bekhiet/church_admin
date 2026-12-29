import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_field_error.freezed.dart';
part 'core_field_error.g.dart';

@coreModel
@coreFromJson
class CoreFieldError with _$CoreFieldError {
  @JsonKey(defaultValue: '')
  final String field;

  @JsonKey(readValue: CoreJson.list, defaultValue: <String>[])
  final List<String> problems;

  const CoreFieldError({
    required this.field,
    required this.problems,
  });

  factory CoreFieldError.fromJson(Json json) => _$CoreFieldErrorFromJson(json);
}

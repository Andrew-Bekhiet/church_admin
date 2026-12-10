import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_field_error.freezed.dart';
part 'core_field_error.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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

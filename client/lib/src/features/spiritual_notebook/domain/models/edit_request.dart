import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'edit_request.freezed.dart';
part 'edit_request.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class EditRequest with _$EditRequest {
  /// `applied_in` of a Church Admin person's request.
  static const String _appliedInChurchAdmin = 'church_admin';

  /// The fields at [key] that this version knows.
  static Object? _knownFields(Map<dynamic, dynamic> json, String key) => {
    for (final MapEntry(:key, :value)
        in (CoreJson.objectOrNull(json, key) ?? const {}).entries)
      if (EditRequestField.values.any((field) => field.wireName == key))
        key: value,
  };

  @JsonKey(defaultValue: '')
  final String id;

  @JsonKey(defaultValue: '')
  final String personRef;

  @JsonKey(defaultValue: '')
  final String displayName;

  @JsonKey(defaultValue: 'pending')
  final String state;

  /// Only the fields asked for; a null value clears the field. A field this
  /// version does not know is left out.
  @JsonKey(readValue: _knownFields)
  final Map<EditRequestField, Object?> changes;

  /// What the Core held when asked. Numbers that came from Church Admin are
  /// always null here.
  @JsonKey(readValue: _knownFields)
  final Map<EditRequestField, Object?> current;

  final String? note;
  final String? appliedIn;
  final String? reason;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? createdAt;

  /// Approved for a Church Admin person: the Core leaves the record to
  /// Church Admin's backend, which applies the change a little later.
  bool get waitsForChurchAdmin => appliedIn == _appliedInChurchAdmin;

  const EditRequest({
    required this.id,
    required this.personRef,
    required this.displayName,
    required this.state,
    required this.changes,
    required this.current,
    this.note,
    this.appliedIn,
    this.reason,
    this.createdAt,
  });

  factory EditRequest.fromJson(Json json) => _$EditRequestFromJson(json);
}

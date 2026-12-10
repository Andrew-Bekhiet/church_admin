import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'person_contact.freezed.dart';
part 'person_contact.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class PersonContact with _$PersonContact {
  final String? birthDate;
  final String? phone;
  final String? fatherPhone;
  final String? motherPhone;

  const PersonContact({
    this.birthDate,
    this.phone,
    this.fatherPhone,
    this.motherPhone,
  });

  factory PersonContact.fromJson(Json json) => _$PersonContactFromJson(json);
}

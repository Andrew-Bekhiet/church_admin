import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'person_contact.freezed.dart';
part 'person_contact.g.dart';

@coreModel
@coreFromJson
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

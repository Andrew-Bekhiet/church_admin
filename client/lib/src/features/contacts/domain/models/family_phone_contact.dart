import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/families/domain/models/person_type.dart';
import 'package:equatable/equatable.dart';

class FamilyPhoneContact with Equatable {
  final PhoneContact contact;
  final PersonType role;
  final String? personId;

  String get roleLabel => t.contacts.phoneBook.familyRoleLabel(role: role.name);

  String get maybeLabelledRole => [role.name, ?contact.label].join(' · ');

  @override
  List<Object?> get props => [contact, role.id, personId];

  const FamilyPhoneContact({
    required this.contact,
    required this.role,
    this.personId,
  });

  factory FamilyPhoneContact.fromJson(Json json) => FamilyPhoneContact(
    contact: PhoneContact.fromJson(json),
    role: PersonType.fromJson(Json.from(json['personType'] as Map)),
    personId: json['personId'] as String?,
  );

  Json toJson() => {
    ...contact.toJson(),
    'personId': personId,
    'personType': role.toJson(),
  };

  Input_ContactsInsertInput toInsertInput({String? familyId}) {
    final insert = contact.toInsertInput().copyWith(
      personTypeId: role.id.toUuid(),
    );

    return switch (familyId) {
      final familyId? => insert.copyWith(familyId: familyId.toUuid()),
      null => insert,
    };
  }

  FamilyPhoneContact copyWith({PhoneContact? contact}) => FamilyPhoneContact(
    contact: contact ?? this.contact,
    role: role,
    personId: personId,
  );
}

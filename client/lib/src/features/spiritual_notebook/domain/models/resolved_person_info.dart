import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A cohort member as Church Admin knows him, joined to the Core's rows on
/// `person_ref`.
class ResolvedPersonInfo extends Equatable {
  static const String coreOnlyFallbackName = 'انضم من الأبلكيشن';
  static const String corePersonPrefix = 'core:';

  final String personRef;
  final String displayName;
  final String? phone;

  /// Church Admin's family numbers, each with whose it is.
  final List<FamilyPhoneContact> familyPhones;

  /// `YYYY-MM-DD`.
  final String? birthDate;
  final Gender? gender;
  final String? studyYearName;

  /// Joined from a class link and has no record in Church Admin.
  bool get isCoreOnly => personRef.startsWith(corePersonPrefix);

  @override
  List<Object?> get props => [
    personRef,
    displayName,
    phone,
    familyPhones,
    birthDate,
    gender,
    studyYearName,
  ];

  const ResolvedPersonInfo({
    required this.personRef,
    required this.displayName,
    this.familyPhones = const [],
    this.phone,
    this.birthDate,
    this.gender,
    this.studyYearName,
  });

  /// A `core:` person, or one Church Admin could not find: the Core sends no
  /// names, so only a placeholder can be shown.
  factory ResolvedPersonInfo.unresolved(String personRef) => ResolvedPersonInfo(
    personRef: personRef,
    displayName: personRef.startsWith(corePersonPrefix)
        ? coreOnlyFallbackName
        : personRef,
  );

  factory ResolvedPersonInfo.fromPerson(Person person) => ResolvedPersonInfo(
    personRef: person.id,
    displayName: person.name,
    phone: person.contacts.firstOrNull?.phone,
    familyPhones: person.familyContacts,
    birthDate: switch (person.birthdate) {
      final date? => CairoDay(
        year: date.year,
        month: date.month,
        day: date.day,
      ).wire,
      null => null,
    },
    gender: person.gender,
    studyYearName: person.studyYear?.name,
  );

  /// What Church Admin holds for [field], as the servant reads it.
  String? churchAdminValueOf(EditRequestField field) => switch (field) {
    EditRequestField.name => displayName,
    EditRequestField.birthDate => birthDate?.leftToRightDate,
    EditRequestField.gender => gender?.label,
    EditRequestField.studyYear => studyYearName,
    EditRequestField.phone => phone?.leftToRightWithArabicDigits,
    EditRequestField.fatherPhone || EditRequestField.motherPhone =>
      familyPhones.isEmpty
          ? null
          : familyPhones
                .map(
                  (family) =>
                      '${family.role.name}: '
                      '${family.contact.phone.leftToRightWithArabicDigits}',
                )
                .join('، '),
  };
}

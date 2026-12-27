import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/first_letter.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A cohort member as Church Admin knows him, joined to the Core's rows on
/// `person_ref`.
class ResolvedPersonInfo extends Equatable {
  static String get coreOnlyFallbackName =>
      t.notebookClass.person.joinedFromApp;
  static const String corePersonPrefix = 'core:';
  static const List<CoreCohortKind> _kindsFromNarrowest = [
    CoreCohortKind.classCohort,
    CoreCohortKind.group,
    CoreCohortKind.service,
    CoreCohortKind.servants,
  ];

  final String personRef;
  final String displayName;
  final String? phone;

  /// Church Admin's family numbers, each with whose it is.
  final List<FamilyPhoneContact> familyPhones;

  /// `YYYY-MM-DD`.
  final String? birthDate;
  final Gender? gender;
  final String? studyYearName;

  /// The Core `ref`s of the classes, services and groups he is in.
  final Set<String> cohortRefs;

  /// Joined from a class link and has no record in Church Admin.
  bool get isCoreOnly => personRef.startsWith(corePersonPrefix);

  String get firstName {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return '';

    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initial =>
      displayName.firstLetter ?? t.notebookClass.person.unknownInitial;

  @override
  List<Object?> get props => [
    personRef,
    displayName,
    phone,
    familyPhones,
    birthDate,
    gender,
    studyYearName,
    cohortRefs,
  ];

  const ResolvedPersonInfo({
    required this.personRef,
    required this.displayName,
    this.familyPhones = const [],
    this.cohortRefs = const {},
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
    cohortRefs: {
      for (final cls in person.classes ?? const <Class>[]) ...[
        '${CoreCohort.classRefPrefix}${cls.id}',
        if (cls.serviceId case final serviceId?)
          '${CoreCohort.serviceRefPrefix}$serviceId',
      ],
      for (final service in person.services ?? const <Service>[])
        '${CoreCohort.serviceRefPrefix}${service.id}',
      for (final group in person.groups ?? const <Group>[])
        '${CoreCohort.groupRefPrefix}${group.id}',
    },
  );

  /// The cohort among [cohorts] that holds him, the most specific first (a
  /// class before its service); null when he is in none of them.
  CoreCohort? cohortIn(List<CoreCohort> cohorts) => cohorts
      .where((c) => !c.isServantsCohort && cohortRefs.contains(c.ref))
      .sortedBy<num>((c) => _kindsFromNarrowest.indexOf(c.kind))
      .firstOrNull;

  /// Whether [role] gives `view` on one of his cohorts, worked out without the
  /// Core's cohort list.
  bool mayBeFollowedBy(CoreUserRole role) =>
      role.churchWide.contains(CoreServantPermission.view) ||
      cohortRefs.any(
        (ref) =>
            role.byCohortRef[ref]?.contains(CoreServantPermission.view) ??
            false,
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
                .join(t.notebook.listSeparator),
  };
}

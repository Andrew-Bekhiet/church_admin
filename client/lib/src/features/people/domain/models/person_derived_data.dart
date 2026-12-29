import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/families/domain/models/person_type.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';

extension PersonDerivedData on Person {
  bool get isStudent => workStatus == WorkStatus.student;

  bool get isUniversityStudent =>
      isStudent && (_studyYearOrder ?? 0) > StudyYear.lastSchoolYearOrder;

  bool get canHaveDiscipline => !isStudent || isUniversityStudent;

  Discipline? get disciplineUnlessInKnownSchoolYear =>
      _isInKnownSchoolYear ? null : discipline;

  int? get _studyYearOrder => studyYear?.order ?? studyYearId;

  bool get _isInKnownSchoolYear =>
      isStudent && !isUniversityStudent && _studyYearOrder != null;

  List<FamilyPhoneContact> get visibleFamilyContacts => switch (personType) {
    PersonType(isFamilyAdmin: true) => const [],
    _ => familyContacts,
  };

  bool spiritDataUpToDate({
    Duration maxAge = Person.maxSpiritDataAge,
    DateTime? now,
  }) {
    final earliestDate = (now ?? DateTime.now()).subtract(maxAge);

    return switch ((lastKodas, lastConfession)) {
      (final kodas?, final confession?) =>
        !kodas.time.isBefore(earliestDate) &&
            !confession.time.isBefore(earliestDate),
      _ => false,
    };
  }
}

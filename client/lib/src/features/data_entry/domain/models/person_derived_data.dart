import 'package:church_admin/church_admin.dart';

extension PersonDerivedData on Person {
  bool get isStudent => workStatus == WorkStatus.student;

  List<FamilyPhoneContact> get visibleFamilyContacts => switch (personType) {
    PersonType(isFamilyAdmin: true) => const [],
    _ => familyContacts,
  };

  bool spiritDataUpToDate({
    Duration maxAge = Person.maxSpiritDataAge,
    DateTime? now,
  }) {
    final earliestDate = (now ?? DateTime.now()).subtract(maxAge);

    return lastKodas != null &&
        lastConfession != null &&
        !lastKodas!.time.isBefore(earliestDate) &&
        !lastConfession!.time.isBefore(earliestDate);
  }
}

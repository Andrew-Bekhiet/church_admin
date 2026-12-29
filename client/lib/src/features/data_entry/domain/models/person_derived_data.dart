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

    return switch ((lastKodas, lastConfession)) {
      (final kodas?, final confession?) =>
        !kodas.time.isBefore(earliestDate) &&
            !confession.time.isBefore(earliestDate),
      _ => false,
    };
  }
}

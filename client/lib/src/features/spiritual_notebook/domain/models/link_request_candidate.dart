import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A person Church Admin holds that a link request may be for.
class LinkRequestCandidate extends Equatable {
  /// Null when the Core has no Church Admin person for this row.
  final String? personRef;
  final String name;
  final String? birthDate;
  final PhoneMatch? phoneMatches;

  /// A person Church Admin holds, not a profile the Core made from a class
  /// link (`core:`).
  bool get isChurchAdminPerson => switch (personRef) {
    final ref? => !ref.startsWith(ResolvedPersonInfo.corePersonPrefix),
    null => false,
  };

  @override
  List<Object?> get props => [personRef, name, birthDate, phoneMatches];

  const LinkRequestCandidate({
    required this.name,
    this.personRef,
    this.birthDate,
    this.phoneMatches,
  });

  factory LinkRequestCandidate.fromJson(Map<String, dynamic> json) =>
      LinkRequestCandidate(
        personRef: json['person_ref']?.toString(),
        name: json['name']?.toString() ?? '',
        birthDate: json['birth_date']?.toString(),
        phoneMatches: PhoneMatch.fromWire(json['phone_matches']?.toString()),
      );
}

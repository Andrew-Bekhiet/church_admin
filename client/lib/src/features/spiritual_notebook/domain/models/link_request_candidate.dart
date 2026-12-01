import 'package:equatable/equatable.dart';

class LinkRequestCandidate extends Equatable {
  final String personRef;
  final String name;
  final String? birthDate;
  final String? phoneMatches;

  @override
  List<Object?> get props => [personRef, name, birthDate, phoneMatches];

  const LinkRequestCandidate({
    required this.personRef,
    required this.name,
    this.birthDate,
    this.phoneMatches,
  });

  factory LinkRequestCandidate.fromJson(Map<String, dynamic> json) =>
      LinkRequestCandidate(
        personRef: json['person_ref']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        birthDate: json['birth_date']?.toString(),
        phoneMatches: json['phone_matches']?.toString(),
      );
}

import 'package:equatable/equatable.dart';

/// What a person wrote when joining from a class link
/// (`source: written`, church-admin.md §A9).
class LinkRequestWritten extends Equatable {
  /// `male` or `female`.
  final String? gender;
  final int? studyYear;
  final String? phone;
  final String? fatherPhone;
  final String? motherPhone;

  @override
  List<Object?> get props => [
    gender,
    studyYear,
    phone,
    fatherPhone,
    motherPhone,
  ];

  const LinkRequestWritten({
    this.gender,
    this.studyYear,
    this.phone,
    this.fatherPhone,
    this.motherPhone,
  });

  factory LinkRequestWritten.fromJson(Map<String, dynamic> json) =>
      LinkRequestWritten(
        gender: json['gender']?.toString(),
        studyYear: (json['study_year'] as num?)?.toInt(),
        phone: json['phone']?.toString(),
        fatherPhone: json['father_phone']?.toString(),
        motherPhone: json['mother_phone']?.toString(),
      );
}

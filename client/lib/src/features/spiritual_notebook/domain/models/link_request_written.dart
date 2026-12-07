import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// What a person wrote when joining from a class link (`source: written`).
class LinkRequestWritten extends Equatable {
  /// `male` or `female`.
  final String? gender;
  final int? studyYear;
  final String? phone;
  final String? fatherPhone;
  final String? motherPhone;

  /// What was written, in words, for the servant deciding the request.
  String get summary => [
    if (EditRequestField.gender.display(gender) case final genderLabel?)
      genderLabel,
    if (EditRequestField.studyYear.display(studyYear) case final year?) year,
    if (phone case final phone?)
      'موبايله: ${phone.leftToRightWithArabicDigits}',
    if (fatherPhone case final phone?)
      'الأب: ${phone.leftToRightWithArabicDigits}',
    if (motherPhone case final phone?)
      'الأم: ${phone.leftToRightWithArabicDigits}',
  ].join('، ');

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

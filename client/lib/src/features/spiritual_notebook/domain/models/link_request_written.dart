import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_request_written.freezed.dart';
part 'link_request_written.g.dart';

/// What a person wrote when joining from a class link (`source: written`).
@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class LinkRequestWritten with _$LinkRequestWritten {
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

  const LinkRequestWritten({
    this.gender,
    this.studyYear,
    this.phone,
    this.fatherPhone,
    this.motherPhone,
  });

  factory LinkRequestWritten.fromJson(Json json) =>
      _$LinkRequestWrittenFromJson(json);
}

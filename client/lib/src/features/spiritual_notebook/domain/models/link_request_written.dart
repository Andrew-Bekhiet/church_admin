import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_request_written.freezed.dart';
part 'link_request_written.g.dart';

/// What a person wrote when joining from a class link (`source: written`).
@coreModel
@coreFromJson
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
      t.notebookRequests.written.phone(
        number: phone.leftToRightWithArabicDigits,
      ),
    if (fatherPhone case final phone?)
      t.notebookRequests.written.fatherPhone(
        number: phone.leftToRightWithArabicDigits,
      ),
    if (motherPhone case final phone?)
      t.notebookRequests.written.motherPhone(
        number: phone.leftToRightWithArabicDigits,
      ),
  ].join(t.notebook.listSeparator);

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

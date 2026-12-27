import 'package:church_admin/src/core/utils/typedefs.dart';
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

import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/phone_match.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_request_candidate.freezed.dart';
part 'link_request_candidate.g.dart';

/// A person Church Admin holds that a link request may be for.
@coreModel
@coreFromJson
class LinkRequestCandidate with _$LinkRequestCandidate {
  /// Null when the Core has no Church Admin person for this row.
  final String? personRef;
  @JsonKey(defaultValue: '')
  final String name;

  final String? birthDate;

  /// Null when the typed phone matches no one, or someone this version does
  /// not know.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final PhoneMatch? phoneMatches;

  /// A person Church Admin holds, not a profile the Core made from a class
  /// link (`core:`).
  bool get isChurchAdminPerson => switch (personRef) {
    final ref? => !ref.startsWith(ResolvedPersonInfo.corePersonPrefix),
    null => false,
  };

  const LinkRequestCandidate({
    required this.name,
    this.personRef,
    this.birthDate,
    this.phoneMatches,
  });

  factory LinkRequestCandidate.fromJson(Json json) =>
      _$LinkRequestCandidateFromJson(json);
}

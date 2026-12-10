import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_request_candidate.freezed.dart';
part 'link_request_candidate.g.dart';

/// A person Church Admin holds that a link request may be for.
@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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

import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_book.freezed.dart';
part 'bible_book.g.dart';

/// A book of the Bible a reading can take (`GET /v1/bible/books`).
@coreModel
@coreFromJson
class BibleBook with _$BibleBook {
  /// The code a reading names it by, such as `ACT`.
  @JsonKey(defaultValue: '')
  final String code;

  @JsonKey(defaultValue: '')
  final String name;

  @JsonKey(defaultValue: 1)
  final int chapters;

  /// A testament this version does not know is the Old one.
  @JsonKey(
    defaultValue: BibleTestament.oldTestament,
    unknownEnumValue: BibleTestament.oldTestament,
  )
  final BibleTestament testament;

  const BibleBook({
    required this.code,
    required this.name,
    required this.chapters,
    required this.testament,
  });

  factory BibleBook.fromJson(Json json) => _$BibleBookFromJson(json);
}

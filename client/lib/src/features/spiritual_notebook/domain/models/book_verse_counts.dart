import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_verse_counts.freezed.dart';
part 'book_verse_counts.g.dart';

/// The last verse number of each chapter of a book, in chapter order.
@coreModel
@coreFromJson
class BookVerseCounts with _$BookVerseCounts {
  @JsonKey(defaultValue: '')
  final String code;

  @JsonKey(readValue: CoreJson.list, defaultValue: <int>[])
  final List<int> verseCounts;

  const BookVerseCounts({required this.code, required this.verseCounts});

  factory BookVerseCounts.fromJson(Json json) =>
      _$BookVerseCountsFromJson(json);
}

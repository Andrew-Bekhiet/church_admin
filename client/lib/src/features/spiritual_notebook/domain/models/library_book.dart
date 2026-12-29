import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_book.freezed.dart';
part 'library_book.g.dart';

@coreModel
@coreFromJson
class LibraryBook with _$LibraryBook {
  @JsonKey(defaultValue: '')
  final String id;

  @JsonKey(defaultValue: '')
  final String title;

  final String? author;
  final String? category;
  final int? pages;
  final String? note;

  @JsonKey(defaultValue: '')
  final String driveUrl;

  final String? driveFileId;

  /// The stages that see it; none for the whole church.
  @JsonKey(readValue: CoreJson.list, defaultValue: <String>[])
  final List<String> stages;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? addedAt;

  @JsonKey(defaultValue: 0)
  final int openedCount;

  @JsonKey(defaultValue: 0)
  final int finishedCount;

  final String? notifyText;

  const LibraryBook({
    required this.id,
    required this.title,
    required this.driveUrl,
    required this.stages,
    required this.openedCount,
    required this.finishedCount,
    this.author,
    this.category,
    this.pages,
    this.note,
    this.driveFileId,
    this.addedAt,
    this.notifyText,
  });

  factory LibraryBook.fromJson(Json json) => _$LibraryBookFromJson(json);
}

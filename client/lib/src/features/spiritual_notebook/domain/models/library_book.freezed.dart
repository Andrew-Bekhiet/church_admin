// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_book.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LibraryBook {
  @override
  bool operator ==(Object other) {
    final _this = this as LibraryBook;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LibraryBook &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.author, _this.author) ||
                other.author == _this.author) &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.pages, _this.pages) ||
                other.pages == _this.pages) &&
            (identical(other.note, _this.note) || other.note == _this.note) &&
            (identical(other.driveUrl, _this.driveUrl) ||
                other.driveUrl == _this.driveUrl) &&
            (identical(other.driveFileId, _this.driveFileId) ||
                other.driveFileId == _this.driveFileId) &&
            const DeepCollectionEquality().equals(other.stages, _this.stages) &&
            (identical(other.addedAt, _this.addedAt) ||
                other.addedAt == _this.addedAt) &&
            (identical(other.openedCount, _this.openedCount) ||
                other.openedCount == _this.openedCount) &&
            (identical(other.finishedCount, _this.finishedCount) ||
                other.finishedCount == _this.finishedCount) &&
            (identical(other.notifyText, _this.notifyText) ||
                other.notifyText == _this.notifyText));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LibraryBook;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.title,
      _this.author,
      _this.category,
      _this.pages,
      _this.note,
      _this.driveUrl,
      _this.driveFileId,
      const DeepCollectionEquality().hash(_this.stages),
      _this.addedAt,
      _this.openedCount,
      _this.finishedCount,
      _this.notifyText,
    );
  }

  @override
  String toString() {
    final _this = this as LibraryBook;
    return 'LibraryBook(id: ${_this.id}, title: ${_this.title}, author: ${_this.author}, category: ${_this.category}, pages: ${_this.pages}, note: ${_this.note}, driveUrl: ${_this.driveUrl}, driveFileId: ${_this.driveFileId}, stages: ${_this.stages}, addedAt: ${_this.addedAt}, openedCount: ${_this.openedCount}, finishedCount: ${_this.finishedCount}, notifyText: ${_this.notifyText})';
  }
}

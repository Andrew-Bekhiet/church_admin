// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'answer_verse.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AnswerVerse {
  @override
  bool operator ==(Object other) {
    final _this = this as AnswerVerse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AnswerVerse &&
            (identical(other.book, _this.book) || other.book == _this.book) &&
            (identical(other.bookName, _this.bookName) ||
                other.bookName == _this.bookName) &&
            (identical(other.chapter, _this.chapter) ||
                other.chapter == _this.chapter) &&
            (identical(other.verse, _this.verse) ||
                other.verse == _this.verse));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AnswerVerse;
    return Object.hash(
      runtimeType,
      _this.book,
      _this.bookName,
      _this.chapter,
      _this.verse,
    );
  }

  @override
  String toString() {
    final _this = this as AnswerVerse;
    return 'AnswerVerse(book: ${_this.book}, bookName: ${_this.bookName}, chapter: ${_this.chapter}, verse: ${_this.verse})';
  }
}
